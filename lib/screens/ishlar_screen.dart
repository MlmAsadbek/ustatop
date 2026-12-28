import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';
import '../utils/pul.dart';
import '../widgets/ish_rasm.dart';
import 'elon_yaratish_screen.dart';

/// Maket: Ishlar tabi. Ochiq e'lonlar; usta ariza yuboradi.
class IshlarScreen extends StatefulWidget {
  const IshlarScreen({super.key});

  @override
  State<IshlarScreen> createState() => _IshlarScreenState();
}

class _IshlarScreenState extends State<IshlarScreen> {
  final _client = Supabase.instance.client;
  final _qidiruv = TextEditingController();
  late final Future<_Boshlangich> _boshlangich = _yuklash();
  late Future<List<Map<String, dynamic>>> _ishlar = _ishlarniOl();
  String _holat = '';

  @override
  void dispose() {
    _qidiruv.dispose();
    super.dispose();
  }

  Future<_Boshlangich> _yuklash() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const _Boshlangich(rol: null, masterId: null);
    final u = await _client.from('users').select('rol').eq('id', uid).maybeSingle();
    final rol = u?['rol'] as String?;
    String? masterId;
    if (rol == 'usta') {
      final m = await _client.from('master_profiles').select('id').eq('user_id', uid).maybeSingle();
      masterId = m?['id'] as String?;
    }
    return _Boshlangich(rol: rol, masterId: masterId);
  }

  Future<List<Map<String, dynamic>>> _ishlarniOl() async {
    final data = await _client
        .from('job_posts')
        .select('id, sarlavha, tavsif, narx_turi, narx, muddat, holat, rasmlar, regions!hudud_id(nomi), categories!category_id(nomi)')
        .eq('holat', 'ochiq')
        .order('yaratilgan_vaqt', ascending: false)
        .limit(50);
    return List<Map<String, dynamic>>.from(data);
  }

  void _xabar(String matn) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(matn)));
  }

  Future<void> _ariza(String ishId, String masterId) async {
    try {
      await _client.from('applications').insert({'job_post_id': ishId, 'master_profile_id': masterId});
      _xabar('Ariza yuborildi');
    } on PostgrestException catch (e) {
      _xabar(e.code == '23505' ? 'Bu e\'longa allaqachon ariza yuborgansiz' : 'Xato: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return FutureBuilder<_Boshlangich>(
      future: _boshlangich,
      builder: (context, bSnap) {
        final b = bSnap.data;
        final body = Column(
          children: [
            Container(
              color: r.karta,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _qidiruv,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Kasb yoki ish bo\'yicha qidiring',
                      prefixIcon: Icon(Icons.search, color: r.matnYumshoq),
                      filled: true,
                      fillColor: r.fon,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final f in ['Hudud', 'Kasb', 'Narx'])
                        ChoiceChip(
                          label: Text(f),
                          selected: _holat == f,
                          selectedColor: r.ukk.withValues(alpha: 0.15),
                          onSelected: (_) => _xabar('Filtr keyingi bosqichda qo\'shiladi'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _ishlar,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(child: Text('Yuklab bo\'lmadi: ${snap.error}'));
                  }
                  final q = _qidiruv.text.trim().toLowerCase();
                  final ishlar = (snap.data ?? [])
                      .where((i) => q.isEmpty || (i['sarlavha'] as String).toLowerCase().contains(q))
                      .toList();
                  if (ishlar.isEmpty) {
                    return Center(child: Text('Hozircha e\'lonlar yo\'q', style: TextStyle(color: r.matnYumshoq)));
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      setState(() => _ishlar = _ishlarniOl());
                      await _ishlar;
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: ishlar.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _IshKarta(
                        ish: ishlar[i],
                        r: r,
                        usta: b?.rol == 'usta' && b?.masterId != null,
                        onAriza: () => _ariza(ishlar[i]['id'] as String, b!.masterId!),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
        return Scaffold(
          backgroundColor: r.fon,
          floatingActionButton: b?.rol == 'ish_beruvchi'
              ? FloatingActionButton.extended(
                  backgroundColor: r.ukk,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: const Text('E\'lon berish'),
                  onPressed: () async {
                    final ok = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const ElonYaratishScreen()),
                    );
                    if (ok == true && mounted) {
                      setState(() => _ishlar = _ishlarniOl());
                    }
                  },
                )
              : null,
          body: body,
        );
      },
    );
  }
}

class _Boshlangich {
  const _Boshlangich({required this.rol, required this.masterId});

  final String? rol;
  final String? masterId;
}

class _IshKarta extends StatelessWidget {
  const _IshKarta({required this.ish, required this.r, required this.usta, required this.onAriza});

  final Map<String, dynamic> ish;
  final Ranglar r;
  final bool usta;
  final VoidCallback onAriza;

  @override
  Widget build(BuildContext context) {
    final hudud = (ish['regions'] as Map?)?['nomi'] ?? '';
    final kasb = (ish['categories'] as Map?)?['nomi'] ?? '';
    final narx = narxMatni(ish);
    final muddat = ish['muddat'] != null ? ' · Muddat ${ish['muddat']}' : '';
    final rasmlar = List<String>.from(ish['rasmlar'] ?? const []);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: r.karta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: r.ajratgich),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rasmlar.isNotEmpty)
            IshRasm(urls: rasmlar, height: 160, fon: r.ajratgich, matn: r.matnYumshoq),
          Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(ish['sarlavha'] as String,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: r.yashilFon, borderRadius: BorderRadius.circular(999)),
                child: Text('Ochiq', style: TextStyle(color: r.yashil, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('${kasb.isEmpty ? '' : '$kasb · '}$hudud$muddat',
              style: TextStyle(fontSize: 13, color: r.matnYumshoq)),
          const SizedBox(height: 6),
          Text(narx, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: r.matn)),
          if (usta) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: r.ukk, padding: const EdgeInsets.symmetric(vertical: 11)),
                onPressed: onAriza,
                child: const Text('Ariza yuborish'),
              ),
            ),
          ],
        ],
          ),
          ),
        ],
      ),
    );
  }
}
