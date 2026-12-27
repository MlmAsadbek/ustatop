import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';
import 'profil_screen.dart';

/// Maket: Profil tabi. O'z profilini ko'rsatadi va tahrirlashga o'tkazadi.
class ProfilTab extends StatefulWidget {
  const ProfilTab({super.key});

  @override
  State<ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<ProfilTab> {
  final _client = Supabase.instance.client;
  late final Future<Map<String, dynamic>> _profil = _yuklash();

  Future<Map<String, dynamic>> _yuklash() async {
    final uid = _client.auth.currentUser?.id;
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
      List<String> kasblar = [];
      if (m != null) {
        final mc = await _client
            .from('master_categories')
            .select('categories(nomi)')
            .eq('master_profile_id', m['id']);
        kasblar = [for (final row in mc) ((row['categories'] as Map?)?['nomi'] ?? '').toString()]
            .where((s) => s.isNotEmpty)
            .toList();
      }
      return {
        'rol': rol,
        'telefon': telefon,
        'ism': '${m?['ism'] ?? ''} ${m?['familiya'] ?? ''}'.trim(),
        'sub': [
          if (kasblar.isNotEmpty) kasblar.join(', '),
          if (m?['tajriba_yili'] != null) '${m?['tajriba_yili']} yil tajriba',
        ].join(' · '),
        'bio': m?['bio'],
        'reyting': m?['reyting_ball'],
      };
    }
    if (rol == 'ish_beruvchi') {
      final e = await _client
          .from('employer_profiles')
          .select('turi, ism, familiya, nomi, bio')
          .eq('user_id', uid)
          .maybeSingle();
      final kompaniya = e?['turi'] == 'kompaniya';
      return {
        'rol': rol,
        'telefon': telefon,
        'ism': kompaniya ? '${e?['nomi'] ?? ''}' : '${e?['ism'] ?? ''} ${e?['familiya'] ?? ''}'.trim(),
        'sub': kompaniya ? 'Kompaniya' : 'Shaxsiy profil',
        'bio': e?['bio'],
        'reyting': null,
      };
    }
    return {};
  }

  String _initials(String s) {
    final parts = s.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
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
        final ism = (p['ism'] as String?) ?? '';
        final rol = p['rol'] as String?;
        final reyting = p['reyting'];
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
                        const SizedBox(height: 6),
                        Text(p['telefon'] as String? ?? '', style: TextStyle(fontSize: 14, color: r.matn)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
                  Text((p['bio'] as String?)?.isNotEmpty == true ? p['bio'] as String : 'Ma\'lumot kiritilmagan',
                      style: TextStyle(fontSize: 14, height: 1.5, color: r.matnYumshoq)),
                ],
              ),
            ),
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
