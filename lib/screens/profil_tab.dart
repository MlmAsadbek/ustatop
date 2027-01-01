import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/tema.dart';
import 'profil_screen.dart';

/// Maket: Profil (Profil-usta / Profil-ish-beruvchi).
/// userId berilmasa — o'z profili (tahrirlash bilan). Berilsa — boshqa foydalanuvchi profili.
class ProfilTab extends StatefulWidget {
  const ProfilTab({super.key, this.userId});

  final String? userId;

  @override
  State<ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<ProfilTab> {
  final _client = Supabase.instance.client;
  late final String? _uid = widget.userId ?? _client.auth.currentUser?.id;
  late final bool _ozim = widget.userId == null || widget.userId == _client.auth.currentUser?.id;
  late final Future<Map<String, dynamic>> _profil = _yuklash();

  Future<Map<String, dynamic>> _yuklash() async {
    final uid = _uid;
    if (uid == null) return {};
    final u = await _client.from('users').select('rol, telefon').eq('id', uid).maybeSingle();
    final rol = u?['rol'] as String?;
    final telefon = u?['telefon'] as String?;
    if (rol == 'usta') {
      final m = await _client
          .from('master_profiles')
          .select('id, ism, familiya, bio, tajriba_yili, reyting_ball')
          .eq('user_id', uid)
          .maybeSingle();
      final kasblar = <String>[];
      if (m != null) {
        final mc = await _client.from('master_categories').select('categories(nomi)').eq('master_profile_id', m['id']);
        for (final row in mc) {
          final nomi = (row['categories'] as Map?)?['nomi'] as String?;
          if (nomi != null) kasblar.add(nomi);
        }
      }
      return {
        'rol': rol,
        'telefon': telefon,
        'bor': m != null,
        'ism': '${m?['ism'] ?? ''} ${m?['familiya'] ?? ''}'.trim(),
        'sub': [
          if (kasblar.isNotEmpty) kasblar.join(', '),
          if (m?['tajriba_yili'] != null) '${m?['tajriba_yili']} yil tajriba',
        ].join(' · '),
        'bio': m?['bio'],
        'reyting': m?['reyting_ball'],
        'master_id': m?['id'],
      };
    }
    if (rol == 'ish_beruvchi') {
      final e = await _client.from('employer_profiles').select('id, turi, ism, familiya, nomi, bio').eq('user_id', uid).maybeSingle();
      final kompaniya = e?['turi'] == 'kompaniya';
      List<Map<String, dynamic>> elonlar = [];
      if (e != null) {
        final el = await _client
            .from('job_posts')
            .select('id, sarlavha, narx_turi, narx')
            .eq('employer_profile_id', e['id'])
            .eq('holat', 'ochiq')
            .order('yaratilgan_vaqt', ascending: false)
            .limit(20);
        elonlar = List<Map<String, dynamic>>.from(el);
      }
      return {
        'rol': rol,
        'telefon': telefon,
        'bor': e != null,
        'ism': kompaniya ? '${e?['nomi'] ?? ''}' : '${e?['ism'] ?? ''} ${e?['familiya'] ?? ''}'.trim(),
        'sub': kompaniya ? 'Kompaniya' : 'Shaxsiy profil',
        'bio': e?['bio'],
        'reyting': null,
        'elonlar': elonlar,
      };
    }
    return {};
  }

  String _initials(String s) {
    final parts = s.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Future<void> _qongiroq(String telefon) async {
    final ok = await launchUrl(Uri(scheme: 'tel', path: telefon));
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Raqam: $telefon')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return FutureBuilder<Map<String, dynamic>>(
      future: _profil,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Yuklab bo\'lmadi: ${snap.error}'));
        }
        final p = snap.data ?? {};
        if (p.isEmpty || p['bor'] != true) {
          return Center(child: Text('Profil topilmadi', style: TextStyle(color: r.matnYumshoq)));
        }
        final ism = (p['ism'] as String?) ?? '';
        final rol = p['rol'] as String?;
        final reyting = p['reyting'];
        final telefon = p['telefon'] as String?;
        final elonlar = (p['elonlar'] as List?) ?? [];
        final bio = p['bio'] as String?;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Karta(
              r: r,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: r.ukk.withValues(alpha: 0.15),
                    child: Text(_initials(ism.isEmpty ? 'U' : ism),
                        style: TextStyle(color: r.ukk, fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ism.isEmpty ? 'Ism Familiya' : ism,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: r.matn)),
                        const SizedBox(height: 2),
                        Text((p['sub'] as String?) ?? '', style: TextStyle(fontSize: 14, color: r.matnYumshoq)),
                        if (telefon != null) ...[
                          const SizedBox(height: 6),
                          Text(telefon, style: TextStyle(fontSize: 14, color: r.matn)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!_ozim && telefon != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: r.ukk),
                  onPressed: () => _qongiroq(telefon),
                  icon: const Icon(Icons.call),
                  label: const Text('Qo\'ng\'iroq qilish'),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (rol == 'usta')
              _Karta(
                r: r,
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(reyting == null ? '—' : reyting.toString(),
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: r.matn)),
                        Text('Reyting', style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        reyting == null ? 'Hali baho yo\'q' : 'Mijozlar bahosi asosida',
                        style: TextStyle(fontSize: 13, color: r.matnYumshoq),
                      ),
                    ),
                  ],
                ),
              ),
            if (rol == 'usta') const SizedBox(height: 12),
            _Karta(
              r: r,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Men haqimda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                  const SizedBox(height: 6),
                  Text(bio != null && bio.isNotEmpty ? bio : 'Ma\'lumot kiritilmagan',
                      style: TextStyle(fontSize: 14, height: 1.5, color: r.matnYumshoq)),
                ],
              ),
            ),
            if (rol == 'usta') ...[
              const SizedBox(height: 12),
              _Karta(
                r: r,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bajargan ishlari', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                    const SizedBox(height: 6),
                    _PortfolioRoyxati(masterId: p['master_id'] as String?, r: r),
                  ],
                ),
              ),
            ],
            if (rol == 'ish_beruvchi') ...[
              const SizedBox(height: 12),
              _Karta(
                r: r,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ish e\'lonlari', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                    const SizedBox(height: 6),
                    if (elonlar.isEmpty)
                      Text('Ochiq e\'lonlar yo\'q', style: TextStyle(fontSize: 14, color: r.matnYumshoq))
                    else
                      for (final el in elonlar)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('• ${(el as Map)['sarlavha']}', style: TextStyle(fontSize: 14, color: r.matn)),
                        ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _Karta(
              r: r,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Izohlar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                  const SizedBox(height: 6),
                  Text('Hali izohlar yo\'q', style: TextStyle(fontSize: 14, color: r.matnYumshoq)),
                ],
              ),
            ),
            if (_ozim) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: r.ukk),
                  onPressed: rol == null
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfilScreen(rol: rol))),
                  child: const Text('Profilni tahrirlash'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Karta extends StatelessWidget {
  const _Karta({required this.r, required this.child});

  final Ranglar r;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: r.karta,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: r.ajratgich),
      ),
      child: child,
    );
  }
}

/// Ustaning portfolio elementlari (ko'rish rejimi). Ish beruvchi ham ko'radi.
class _PortfolioRoyxati extends StatelessWidget {
  const _PortfolioRoyxati({required this.masterId, required this.r});

  final String? masterId;
  final Ranglar r;

  Future<List<Map<String, dynamic>>> _yuklash() async {
    if (masterId == null) return [];
    final data = await Supabase.instance.client
        .from('portfolio_items')
        .select('id, sarlavha, tavsif, portfolio_images(fayl_manzili, tartib_raqami)')
        .eq('master_profile_id', masterId!)
        .order('yaratilgan_vaqt', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _yuklash(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final royxat = snap.data ?? const [];
        if (royxat.isEmpty) {
          return Text('Hali ishlar qo\'shilmagan', style: TextStyle(fontSize: 14, color: r.matnYumshoq));
        }
        return Column(
          children: [
            for (final it in royxat)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: _birinchiRasm(it),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(it['sarlavha'] as String,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: r.matn)),
                          if ((it['tavsif'] as String?)?.isNotEmpty ?? false)
                            Text(it['tavsif'] as String,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, color: r.matnYumshoq)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _birinchiRasm(Map<String, dynamic> it) {
    final rasmlar = List<Map<String, dynamic>>.from(it['portfolio_images'] ?? const [])
      ..sort((a, b) => (a['tartib_raqami'] as int).compareTo(b['tartib_raqami'] as int));
    if (rasmlar.isEmpty) {
      return Container(color: r.ajratgich, child: Icon(Icons.image_outlined, color: r.matnYumshoq));
    }
    return Image.network(
      rasmlar.first['fayl_manzili'] as String,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: r.ajratgich),
    );
  }
}
