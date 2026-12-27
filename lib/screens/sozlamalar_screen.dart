import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

/// Maket: Sozlamalar. Telefon, bildirishnomalar, qidiruv, mavzu, til.
class SozlamalarScreen extends StatefulWidget {
  const SozlamalarScreen({super.key});

  @override
  State<SozlamalarScreen> createState() => _SozlamalarScreenState();
}

class _SozlamalarScreenState extends State<SozlamalarScreen> {
  final _client = Supabase.instance.client;

  String _telefon = '—';
  String? _rol;
  bool _qidiruvda = true;
  bool _bildAriza = true;
  bool _bildXabar = true;
  bool _bildSharh = true;
  String _til = 'O\'zbekcha';
  bool _yuklanmoqda = true;

  static const _tillar = ['O\'zbekcha', 'Русский', 'English'];

  @override
  void initState() {
    super.initState();
    _yuklash();
  }

  Future<void> _yuklash() async {
    try {
      final p = await SharedPreferences.getInstance();
      _bildAriza = p.getBool('bild_ariza') ?? true;
      _bildXabar = p.getBool('bild_xabar') ?? true;
      _bildSharh = p.getBool('bild_sharh') ?? true;
      _til = p.getString('til') ?? _til;

      final uid = _client.auth.currentUser?.id;
      if (uid != null) {
        final u = await _client.from('users').select('telefon, rol').eq('id', uid).maybeSingle();
        _telefon = (u?['telefon'] as String?) ?? '—';
        _rol = u?['rol'] as String?;
        if (_rol == 'usta') {
          final m = await _client
              .from('master_profiles')
              .select('qidiruvda_korinadi')
              .eq('user_id', uid)
              .maybeSingle();
          _qidiruvda = (m?['qidiruvda_korinadi'] as bool?) ?? true;
        }
      }
    } catch (e) {
      _xabar('Ma\'lumotni yuklab bo\'lmadi: $e');
    }
    if (mounted) setState(() => _yuklanmoqda = false);
  }

  void _xabar(String matn) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(matn)));
  }

  Future<void> _bildirishnoma(String kalit, bool qiymat, void Function(bool) ornat) async {
    setState(() => ornat(qiymat));
    final p = await SharedPreferences.getInstance();
    await p.setBool(kalit, qiymat);
  }

  Future<void> _qidiruvniSaqlash(bool qiymat) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    setState(() => _qidiruvda = qiymat);
    try {
      await _client.from('master_profiles').update({'qidiruvda_korinadi': qiymat}).eq('user_id', uid);
    } catch (e) {
      _xabar('Saqlashda xato: $e');
    }
  }

  Future<void> _tilniSaqlash(String til) async {
    setState(() => _til = til);
    final p = await SharedPreferences.getInstance();
    await p.setString('til', til);
    _xabar('Til o\'zgarishi keyingi versiyada ishlaydi');
  }

  Widget _bolim(BuildContext context, String sarlavha, List<Widget> qatorlar) {
    final r = ranglarOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
          child: Text(sarlavha,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: r.matnYumshoq, letterSpacing: 0.4)),
        ),
        Container(
          decoration: BoxDecoration(
            color: r.karta,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: r.ajratgich),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < qatorlar.length; i++) ...[
                if (i > 0) Divider(height: 1, color: r.ajratgich),
                qatorlar[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    final mavzuTungi = temaRejimi.value == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        title: const Text('Sozlamalar'),
      ),
      body: _yuklanmoqda
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _bolim(context, 'HISOB', [
                  ListTile(
                    title: Text('Shaxsiy ma\'lumotlar', style: TextStyle(color: r.matn)),
                    trailing: Icon(Icons.chevron_right, color: r.matnYumshoq),
                    onTap: () => _xabar('Bu bo\'lim tez orada'),
                  ),
                  ListTile(
                    title: Text('Telefon raqami', style: TextStyle(color: r.matn)),
                    trailing: Text(_telefon, style: TextStyle(color: r.matnYumshoq)),
                  ),
                ]),
                const SizedBox(height: 14),
                _bolim(context, 'BILDIRISHNOMALAR', [
                  CheckboxListTile(
                    title: Text('Yangi arizalar', style: TextStyle(color: r.matn)),
                    value: _bildAriza,
                    activeColor: r.ukk,
                    controlAffinity: ListTileControlAffinity.trailing,
                    onChanged: (v) => _bildirishnoma('bild_ariza', v ?? false, (x) => _bildAriza = x),
                  ),
                  CheckboxListTile(
                    title: Text('Yangi xabarlar', style: TextStyle(color: r.matn)),
                    value: _bildXabar,
                    activeColor: r.ukk,
                    controlAffinity: ListTileControlAffinity.trailing,
                    onChanged: (v) => _bildirishnoma('bild_xabar', v ?? false, (x) => _bildXabar = x),
                  ),
                  CheckboxListTile(
                    title: Text('Sharhlar va baholar', style: TextStyle(color: r.matn)),
                    value: _bildSharh,
                    activeColor: r.ukk,
                    controlAffinity: ListTileControlAffinity.trailing,
                    onChanged: (v) => _bildirishnoma('bild_sharh', v ?? false, (x) => _bildSharh = x),
                  ),
                ]),
                if (_rol == 'usta') ...[
                  const SizedBox(height: 14),
                  _bolim(context, 'MAXFIYLIK', [
                    CheckboxListTile(
                      title: Text('Profilim qidiruvda ko\'rinsin', style: TextStyle(color: r.matn)),
                      value: _qidiruvda,
                      activeColor: r.ukk,
                      controlAffinity: ListTileControlAffinity.trailing,
                      onChanged: (v) => _qidiruvniSaqlash(v ?? false),
                    ),
                  ]),
                ],
                const SizedBox(height: 14),
                _bolim(context, 'MAVZU', [
                  ListTile(
                    title: Text('Kunduzgi', style: TextStyle(color: r.matn)),
                    trailing: Icon(
                      !mavzuTungi ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: r.ukk,
                    ),
                    onTap: () => temaniSaqlash(ThemeMode.light),
                  ),
                  ListTile(
                    title: Text('Tungi', style: TextStyle(color: r.matn)),
                    trailing: Icon(
                      mavzuTungi ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: r.ukk,
                    ),
                    onTap: () => temaniSaqlash(ThemeMode.dark),
                  ),
                ]),
                const SizedBox(height: 14),
                _bolim(context, 'ILOVA', [
                  ListTile(
                    title: Text('Til', style: TextStyle(color: r.matn)),
                    trailing: DropdownButton<String>(
                      value: _til,
                      underline: const SizedBox.shrink(),
                      items: [for (final t in _tillar) DropdownMenuItem(value: t, child: Text(t))],
                      onChanged: (v) {
                        if (v != null) _tilniSaqlash(v);
                      },
                    ),
                  ),
                  ListTile(
                    title: Text('Versiya', style: TextStyle(color: r.matn)),
                    trailing: Text('1.0.0', style: TextStyle(color: r.matnYumshoq)),
                  ),
                  ListTile(
                    title: Text('Maxfiylik siyosati', style: TextStyle(color: r.matn)),
                    trailing: Icon(Icons.chevron_right, color: r.matnYumshoq),
                    onTap: () => _xabar('Bu bo\'lim tez orada'),
                  ),
                ]),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: r.karta,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF3C5C5)),
                  ),
                  child: ListTile(
                    title: const Text('Hisobni o\'chirish',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFFD93636), fontWeight: FontWeight.w600)),
                    onTap: () => _xabar('Hisobni o\'chirish keyingi bosqichda qo\'shiladi'),
                  ),
                ),
              ],
            ),
    );
  }
}
