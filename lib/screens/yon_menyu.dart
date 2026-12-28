import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';
import 'arizalar_screen.dart';
import 'portfolio_screen.dart';
import 'sozlamalar_screen.dart';
import 'tanishuv_screen.dart';

/// Maket: Yon menyu (chap tomondan ochiladi).
class YonMenyu extends StatefulWidget {
  const YonMenyu({super.key});

  @override
  State<YonMenyu> createState() => _YonMenyuState();
}

class _YonMenyuState extends State<YonMenyu> {
  final _client = Supabase.instance.client;
  late final Future<Map<String, String>> _profil = _profilYuklash();

  Future<Map<String, String>> _profilYuklash() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return {};
    final u = await _client.from('users').select('rol').eq('id', uid).maybeSingle();
    final rol = u?['rol'] as String?;
    if (rol == 'usta') {
      final m = await _client.from('master_profiles').select('ism, familiya').eq('user_id', uid).maybeSingle();
      return {'ism': '${m?['ism'] ?? ''} ${m?['familiya'] ?? ''}'.trim(), 'rol': 'Usta'};
    }
    if (rol == 'ish_beruvchi') {
      final e = await _client
          .from('employer_profiles')
          .select('turi, ism, familiya, nomi')
          .eq('user_id', uid)
          .maybeSingle();
      final ism = e?['turi'] == 'kompaniya'
          ? '${e?['nomi'] ?? ''}'
          : '${e?['ism'] ?? ''} ${e?['familiya'] ?? ''}';
      return {'ism': ism.trim(), 'rol': 'Ish beruvchi'};
    }
    return {};
  }

  String _initials(String ism) {
    final parts = ism.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  void _tez(BuildContext context) {
    Scaffold.of(context).closeDrawer();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu bo\'lim tez orada')));
  }

  /// Usta: o'z arizalari. Ish beruvchi: e'lonlariga kelgan arizalar.
  Future<void> _arizalar(BuildContext context) async {
    final nav = Navigator.of(context);
    Scaffold.of(context).closeDrawer();
    final p = await _profil;
    final usta = p['rol'] == 'Usta';
    nav.push(MaterialPageRoute(builder: (_) => ArizalarScreen(usta: usta)));
  }

  Future<void> _portfolio(BuildContext context) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Scaffold.of(context).closeDrawer();
    final p = await _profil;
    if (p['rol'] != 'Usta') {
      messenger.showSnackBar(const SnackBar(content: Text("Portfolio faqat ustalar uchun")));
      return;
    }
    nav.push(MaterialPageRoute(builder: (_) => const PortfolioScreen()));
  }

  void _sozlamalar(BuildContext context) {
    final nav = Navigator.of(context);
    Scaffold.of(context).closeDrawer();
    nav.push(MaterialPageRoute(builder: (_) => const SozlamalarScreen()));
  }

  Future<void> _chiqish(BuildContext context) async {
    final nav = Navigator.of(context);
    await _client.auth.signOut();
    nav.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const TanishuvScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    final muted = TextStyle(fontSize: 12, color: r.matnYumshoq, fontWeight: FontWeight.w600, letterSpacing: 0.4);
    Widget punkt(String matn, {required VoidCallback onTap, Color? rang}) => ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          title: Text(matn, style: TextStyle(fontSize: 15, color: rang ?? r.matn)),
          onTap: onTap,
        );

    return Drawer(
      width: 300,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FutureBuilder<Map<String, String>>(
              future: _profil,
              builder: (context, snap) {
                final ism = snap.data?['ism'] ?? '';
                final rol = snap.data?['rol'] ?? '';
                return Container(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: r.ajratgich))),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: r.ukk.withValues(alpha: 0.15),
                        child: Text(_initials(ism.isEmpty ? 'USTATOP' : ism),
                            style: TextStyle(color: r.ukk, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ism.isEmpty ? 'Ism Familiya' : ism,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                            const SizedBox(height: 2),
                            Text(rol.isEmpty ? ' ' : rol, style: TextStyle(fontSize: 13, color: r.matnYumshoq)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 6), child: Text('PROFIL', style: muted)),
                  punkt('Profilim', onTap: () => _tez(context)),
                  punkt('Portfolio', onTap: () => _portfolio(context)),
                  punkt('Reyting va sharhlar', onTap: () => _tez(context)),
                  punkt('Tasdiqlangan hamkorliklar', onTap: () => _tez(context)),
                  Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 6), child: Text('ISHLAR', style: muted)),
                  punkt('Mening arizalarim', onTap: () => _arizalar(context)),
                  punkt('Mening e\'lonlarim', onTap: () => _arizalar(context)),
                  Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 6), child: Text('BOSHQA', style: muted)),
                  punkt('Hujjatlar va tasdiqlash', onTap: () => _tez(context)),
                  punkt('Shikoyat qilish', onTap: () => _tez(context)),
                  punkt('Yordam', onTap: () => _tez(context)),
                  punkt('Sozlamalar', onTap: () => _sozlamalar(context)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: r.ajratgich))),
              child: TextButton(
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  foregroundColor: const Color(0xFFD93636),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => _chiqish(context),
                child: const Text('Chiqish', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
