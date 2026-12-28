import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

/// Maket: Yangi e'lon (ish beruvchi). job_posts ga yoziladi.
class ElonYaratishScreen extends StatefulWidget {
  const ElonYaratishScreen({super.key});

  @override
  State<ElonYaratishScreen> createState() => _ElonYaratishScreenState();
}

class _ElonYaratishScreenState extends State<ElonYaratishScreen> {
  final _client = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  final _sarlavha = TextEditingController();
  final _tavsif = TextEditingController();
  final _muddat = TextEditingController();
  final _summa = TextEditingController();

  List<Map<String, dynamic>> _kasblar = [];
  List<Map<String, dynamic>> _viloyatlar = [];
  List<Map<String, dynamic>> _tumanlar = [];
  String? _kasbId;
  String? _viloyatId;
  String? _tumanId;
  bool _kelishiladi = false;
  bool _saqlanmoqda = false;
  final List<XFile> _media = [];
  static const _maxFayl = 5;

  @override
  void initState() {
    super.initState();
    _yuklash();
  }

  @override
  void dispose() {
    for (final c in [_sarlavha, _tavsif, _muddat, _summa]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _yuklash() async {
    try {
      final k = await _client.from('categories').select('id, nomi').order('nomi');
      final v = await _client.from('regions').select('id, nomi').isFilter('ota_hudud_id', null).order('nomi');
      if (!mounted) return;
      setState(() {
        _kasblar = List<Map<String, dynamic>>.from(k);
        _viloyatlar = List<Map<String, dynamic>>.from(v);
      });
    } catch (e) {
      _xabar('Ro\'yxatni yuklab bo\'lmadi: $e');
    }
  }

  Future<void> _tumanlarniOl(String viloyatId) async {
    final t = await _client.from('regions').select('id, nomi').eq('ota_hudud_id', viloyatId).order('nomi');
    if (!mounted) return;
    setState(() => _tumanlar = List<Map<String, dynamic>>.from(t));
  }

  void _xabar(String matn) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(matn)));
  }

  Future<void> _joylash() async {
    if (!_formKey.currentState!.validate()) return;
    if (_kasbId == null) return _xabar('Kasbni tanlang');
    if (_viloyatId == null) return _xabar('Hududni tanlang');
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return _xabar('Avval tizimga kiring');

    final summa = num.tryParse(_summa.text.replaceAll(' ', ''));
    if (!_kelishiladi && summa == null) return _xabar('Summani to\'g\'ri kiriting');

    setState(() => _saqlanmoqda = true);
    try {
      final e = await _client.from('employer_profiles').select('id').eq('user_id', uid).maybeSingle();
      if (e == null) {
        _xabar('Avval ish beruvchi profilini to\'ldiring');
        return;
      }
      final rasmlar = <String>[];
      for (var i = 0; i < _media.length; i++) {
        final f = _media[i];
        final ext = f.name.contains('.') ? f.name.split('.').last.toLowerCase() : 'jpg';
        final yo = '$uid/${DateTime.now().millisecondsSinceEpoch}_$i.$ext';
        await _client.storage.from('ish-rasmlari').uploadBinary(
              yo,
              await f.readAsBytes(),
              fileOptions: FileOptions(contentType: f.mimeType ?? 'application/octet-stream'),
            );
        rasmlar.add(_client.storage.from('ish-rasmlari').getPublicUrl(yo));
      }
      await _client.from('job_posts').insert({
        'rasmlar': rasmlar,
        'employer_profile_id': e['id'],
        'category_id': _kasbId,
        'hudud_id': _tumanId ?? _viloyatId,
        'sarlavha': _sarlavha.text.trim(),
        'tavsif': _tavsif.text.trim().isEmpty ? null : _tavsif.text.trim(),
        'narx_turi': _kelishiladi ? 'kelishiladi' : 'belgilangan',
        'narx': _kelishiladi ? null : summa,
        'muddat': _muddat.text.trim().isEmpty ? null : _muddat.text.trim(),
        'holat': 'ochiq',
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      _xabar('Joylashda xato: $e');
    } finally {
      if (mounted) setState(() => _saqlanmoqda = false);
    }
  }

  String? _majburiy(String? v) => (v == null || v.trim().isEmpty) ? 'Majburiy maydon' : null;

  Future<void> _mediaTanlash() async {
    if (_media.length >= _maxFayl) return _xabar('Ko\'pi bilan $_maxFayl ta fayl qo\'shish mumkin');
    final tur = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Rasmlar'),
              onTap: () => Navigator.pop(ctx, 'rasm'),
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: const Text('Video (1 daqiqagacha)'),
              onTap: () => Navigator.pop(ctx, 'video'),
            ),
          ],
        ),
      ),
    );
    final picker = ImagePicker();
    final qolgan = _maxFayl - _media.length;
    if (tur == 'rasm') {
      final rasmlar = await picker.pickMultiImage(imageQuality: 80, limit: qolgan);
      if (rasmlar.isNotEmpty) setState(() => _media.addAll(rasmlar.take(qolgan)));
    } else if (tur == 'video') {
      final video = await picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(minutes: 1));
      if (video != null) setState(() => _media.add(video));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Yangi e\'lon')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _kasbId,
              decoration: const InputDecoration(labelText: 'Kasb'),
              items: [for (final k in _kasblar) DropdownMenuItem(value: k['id'] as String, child: Text(k['nomi'] as String))],
              onChanged: (v) => setState(() => _kasbId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _viloyatId,
              decoration: const InputDecoration(labelText: 'Viloyat'),
              items: [for (final v in _viloyatlar) DropdownMenuItem(value: v['id'] as String, child: Text(v['nomi'] as String))],
              onChanged: (id) {
                setState(() {
                  _viloyatId = id;
                  _tumanId = null;
                  _tumanlar = [];
                });
                if (id != null) _tumanlarniOl(id);
              },
            ),
            const SizedBox(height: 12),
            if (_tumanlar.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _tumanId,
                decoration: const InputDecoration(labelText: 'Tuman (ixtiyoriy)'),
                items: [for (final t in _tumanlar) DropdownMenuItem(value: t['id'] as String, child: Text(t['nomi'] as String))],
                onChanged: (v) => setState(() => _tumanId = v),
              ),
            if (_tumanlar.isNotEmpty) const SizedBox(height: 12),
            TextFormField(
              controller: _sarlavha,
              decoration: const InputDecoration(labelText: 'Sarlavha', hintText: 'Masalan: hammom ta\'mirlash'),
              validator: _majburiy,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tavsif,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Ish haqida', hintText: 'Ish hajmi, shartlar, materiallar'),
            ),
            const SizedBox(height: 16),
            Text('Narx', style: TextStyle(fontWeight: FontWeight.w600, color: r.matn)),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Belgilangan')),
                ButtonSegment(value: true, label: Text('Kelishiladi')),
              ],
              selected: {_kelishiladi},
              onSelectionChanged: (s) => setState(() => _kelishiladi = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _muddat,
                    decoration: const InputDecoration(labelText: 'Muddat', hintText: '2 hafta'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _summa,
                    enabled: !_kelishiladi,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Summa (so\'m)', hintText: '2000000'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _saqlanmoqda ? null : _mediaTanlash,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_media.isEmpty
                  ? 'Rasm yoki video qo\'shish'
                  : '${_media.length} ta fayl tanlandi (qo\'shish)'),
            ),
            if (_media.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _media.length; i++)
                    InputChip(
                      avatar: Icon(
                        _media[i].mimeType?.startsWith('video') ?? false
                            ? Icons.videocam_outlined
                            : Icons.image_outlined,
                        size: 18,
                      ),
                      label: Text(_media[i].name, overflow: TextOverflow.ellipsis),
                      onDeleted: _saqlanmoqda ? null : () => setState(() => _media.removeAt(i)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: r.ukk),
                onPressed: _saqlanmoqda ? null : _joylash,
                child: Text(_saqlanmoqda ? 'Joylanmoqda...' : 'E\'lonni joylash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
