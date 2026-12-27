import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'main_screen.dart';
import 'tayyor_screen.dart';

/// Maket: Profil to'ldirish (usta yoki ish beruvchi). rol: 'usta' | 'ish_beruvchi'
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key, required this.rol});

  final String rol;

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final _client = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final _ism = TextEditingController();
  final _familiya = TextEditingController();
  final _telefon = TextEditingController();
  final _bio = TextEditingController();
  final _nomi = TextEditingController();
  final _tajriba = TextEditingController();

  List<Map<String, dynamic>> _viloyatlar = [];
  List<Map<String, dynamic>> _kasblar = [];
  final Set<String> _tanlanganKasblar = {};
  String? _viloyatId;
  String? _tumanId;
  bool _kompaniya = false;
  bool _qidiruvda = true;
  bool _saqlanmoqda = false;

  bool get _isUsta => widget.rol == 'usta';

  @override
  void initState() {
    super.initState();
    _yuklash();
  }

  @override
  void dispose() {
    for (final c in [_ism, _familiya, _telefon, _bio, _nomi, _tajriba]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _yuklanmoqda = true;
  String? _yuklashXato;

  Future<void> _yuklash() async {
    setState(() {
      _yuklanmoqda = true;
      _yuklashXato = null;
    });
    try {
      final v = await _client.from('regions').select('id,nomi').isFilter('ota_hudud_id', null).order('nomi');
      final k = await _client.from('categories').select('id,nomi').eq('faol', true).order('nomi');
      if (!mounted) return;
      setState(() {
        _viloyatlar = List<Map<String, dynamic>>.from(v);
        _kasblar = List<Map<String, dynamic>>.from(k);
        _yuklanmoqda = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _yuklanmoqda = false;
        _yuklashXato = 'Ro\'yxatni yuklab bo\'lmadi: $e';
      });
    }
  }

  Future<List<Map<String, dynamic>>> _tumanlar(String viloyatId) async {
    final t = await _client.from('regions').select('id,nomi').eq('ota_hudud_id', viloyatId).order('nomi');
    return List<Map<String, dynamic>>.from(t);
  }

  Future<void> _saqlash() async {
    if (!_formKey.currentState!.validate()) return;
    if (_viloyatId == null) {
      _xabar('Viloyatni tanlang');
      return;
    }
    final user = _client.auth.currentUser;
    if (user == null) {
      _xabar('Avval tizimga kiring');
      return;
    }

    setState(() => _saqlanmoqda = true);
    try {
      final hududId = _tumanId ?? _viloyatId;

      // 1) Asosiy hisob: telefon va rol (funksiya orqali, email auth'dan olinadi)
      await _client.rpc('save_my_user', params: {
        'p_telefon': _telefon.text.trim(),
        'p_rol': widget.rol,
      });

      // 2) Profil
      if (_isUsta) {
        final profil = await _client.from('master_profiles').upsert({
          'user_id': user.id,
          'ism': _ism.text.trim(),
          'familiya': _familiya.text.trim(),
          'hudud_id': hududId,
          'tajriba_yili': int.tryParse(_tajriba.text.trim()),
          'qidiruvda_korinadi': _qidiruvda,
        }, onConflict: 'user_id').select('id').single();

        // Kasblarni yangilash: avval eskisini o'chirish, keyin tanlanganlarni yozish
        await _client.from('master_categories').delete().eq('master_profile_id', profil['id']);
        if (_tanlanganKasblar.isNotEmpty) {
          await _client.from('master_categories').insert([
            for (final kid in _tanlanganKasblar) {'master_profile_id': profil['id'], 'category_id': kid},
          ]);
        }
      } else {
        await _client.from('employer_profiles').upsert({
          'user_id': user.id,
          'turi': _kompaniya ? 'kompaniya' : 'shaxsiy',
          'ism': _ism.text.trim(),
          'familiya': _familiya.text.trim(),
          'nomi': _kompaniya ? _nomi.text.trim() : null,
          'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
          'hudud_id': hududId,
        }, onConflict: 'user_id');
      }

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const TayyorScreen()),
        (_) => false,
      );
    } on PostgrestException catch (e) {
      _xabar(e.code == '23505'
          ? 'Bu telefon raqami boshqa hisobga bog\'langan. Boshqa raqam kiriting.'
          : 'Saqlashda xato: ${e.message}');
    } catch (e) {
      _xabar('Saqlashda xato: $e');
    } finally {
      if (mounted) setState(() => _saqlanmoqda = false);
    }
  }

  void _xabar(String matn) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(matn)));
  }

  String? _majburiy(String? v) => (v == null || v.trim().isEmpty) ? 'Majburiy maydon' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isUsta ? 'Usta profili' : 'Ish beruvchi profili')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!_isUsta) ...[
              const Text('Kim sifatida ishlaysiz?'),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Shaxsiy')),
                  ButtonSegment(value: true, label: Text('Kompaniya')),
                ],
                selected: {_kompaniya},
                onSelectionChanged: (s) => setState(() => _kompaniya = s.first),
              ),
              const SizedBox(height: 16),
              if (_kompaniya)
                TextFormField(
                  controller: _nomi,
                  decoration: const InputDecoration(labelText: 'Kompaniya nomi'),
                  validator: _majburiy,
                ),
            ],
            TextFormField(
              controller: _ism,
              decoration: const InputDecoration(labelText: 'Ism'),
              validator: _majburiy,
            ),
            TextFormField(
              controller: _familiya,
              decoration: const InputDecoration(labelText: 'Familiya'),
              validator: _majburiy,
            ),
            const SizedBox(height: 12),
            if (_yuklashXato != null) ...[
              Text(_yuklashXato!, style: const TextStyle(color: Colors.redAccent)),
              TextButton(onPressed: _yuklash, child: const Text('Qayta urinish')),
            ] else if (!_yuklanmoqda && _viloyatlar.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('Viloyatlar topilmadi. Supabase\'da 003_seed.sql ishga tushirilganini tekshiring.',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            DropdownButtonFormField<String>(
              initialValue: _viloyatId,
              hint: Text(_yuklanmoqda ? 'Yuklanmoqda...' : 'Viloyatni tanlang'),
              decoration: const InputDecoration(labelText: 'Viloyat'),
              items: [
                for (final v in _viloyatlar) DropdownMenuItem(value: v['id'] as String, child: Text(v['nomi'] as String)),
              ],
              onChanged: (id) => setState(() {
                _viloyatId = id;
                _tumanId = null;
              }),
            ),
            const SizedBox(height: 12),
            if (_viloyatId != null)
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _tumanlar(_viloyatId!),
                builder: (context, snap) {
                  final tumanlar = snap.data ?? [];
                  return DropdownButtonFormField<String>(
                    initialValue: _tumanId,
                    decoration: const InputDecoration(labelText: 'Tuman (ixtiyoriy)'),
                    items: [
                      for (final t in tumanlar) DropdownMenuItem(value: t['id'] as String, child: Text(t['nomi'] as String)),
                    ],
                    onChanged: (id) => setState(() => _tumanId = id),
                  );
                },
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefon,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefon raqami',
                helperText: 'Profilingizda hammaga ko\'rinadi, bog\'lanish uchun',
              ),
              validator: _majburiy,
            ),
            if (_isUsta) ...[
              const SizedBox(height: 20),
              const Text('Kasb (ixtiyoriy, bir nechta tanlash mumkin)'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in _kasblar)
                    FilterChip(
                      label: Text(k['nomi'] as String),
                      selected: _tanlanganKasblar.contains(k['id']),
                      onSelected: (on) => setState(() {
                        on ? _tanlanganKasblar.add(k['id'] as String) : _tanlanganKasblar.remove(k['id']);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tajriba,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Ish tajribasi (yil, ixtiyoriy)'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Profilim qidiruvda ko\'rinsin'),
                value: _qidiruvda,
                onChanged: (v) => setState(() => _qidiruvda = v),
              ),
            ] else ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _bio,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Men haqimda (ixtiyoriy)'),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _saqlanmoqda ? null : _saqlash,
                child: Text(_saqlanmoqda ? 'Saqlanmoqda...' : 'Saqlash va davom etish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
