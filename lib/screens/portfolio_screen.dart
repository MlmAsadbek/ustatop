import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

const _bucket = 'portfolio-rasmlari';
const _maxRasm = 8;

/// Usta portfolios: bajargan ishlar rasmlari bilan.
class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final _client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _royxat = _yuklash();

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];
    final m = await _client.from('master_profiles').select('id').eq('user_id', uid).maybeSingle();
    if (m == null) return [];
    final data = await _client
        .from('portfolio_items')
        .select('id, sarlavha, tavsif, portfolio_images(fayl_manzili, tartib_raqami)')
        .eq('master_profile_id', m['id'])
        .order('yaratilgan_vaqt', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  void _yangile() => setState(() => _royxat = _yuklash());

  Future<void> _yangiQoshish() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const _YangiPortfolio()),
    );
    if (ok == true) _yangile();
  }

  Future<void> _ochirish(String id) async {
    final tasdiq = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Ishni o'chirish"),
        content: const Text("Bu portfolio elementi o'chiriladi. Davom etasizmi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Bekor')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("O'chirish")),
        ],
      ),
    );
    if (tasdiq != true) return;
    try {
      await _client.from('portfolio_items').delete().eq('id', id);
      _yangile();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("O'chirilmadi: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _yangiQoshish,
        icon: const Icon(Icons.add),
        label: const Text("Ish qo'shish"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _royxat,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text("Yuklab bo'lmadi", style: TextStyle(color: r.matnYumshoq)));
          }
          final royxat = snap.data ?? const [];
          if (royxat.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  "Hali ish qo'shilmagan.\nBajargan ishlaringiz rasmlarini qo'shing.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: r.matnYumshoq),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: royxat.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _karta(context, royxat[i]),
          );
        },
      ),
    );
  }

  Widget _karta(BuildContext context, Map<String, dynamic> it) {
    final r = ranglarOf(context);
    final rasmlar = List<Map<String, dynamic>>.from(it['portfolio_images'] ?? const [])
      ..sort((a, b) => (a['tartib_raqami'] as int).compareTo(b['tartib_raqami'] as int));
    final birinchi = rasmlar.isEmpty ? null : rasmlar.first['fayl_manzili'] as String;
    final tavsif = it['tavsif'] as String?;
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
          SizedBox(
            height: 170,
            width: double.infinity,
            child: birinchi == null
                ? Container(
                    color: r.ajratgich,
                    alignment: Alignment.center,
                    child: Icon(Icons.image_outlined, size: 40, color: r.matnYumshoq),
                  )
                : Image.network(
                    birinchi,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: r.ajratgich),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(it['sarlavha'] as String,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                      if (tavsif != null && tavsif.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(tavsif, style: TextStyle(color: r.matnYumshoq)),
                      ],
                      if (rasmlar.length > 1) ...[
                        const SizedBox(height: 4),
                        Text('${rasmlar.length} ta rasm',
                            style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _ochirish(it['id'] as String),
                  icon: Icon(Icons.delete_outline, color: r.xavf),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _YangiPortfolio extends StatefulWidget {
  const _YangiPortfolio();

  @override
  State<_YangiPortfolio> createState() => _YangiPortfolioState();
}

class _YangiPortfolioState extends State<_YangiPortfolio> {
  final _client = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  final _sarlavha = TextEditingController();
  final _tavsif = TextEditingController();
  final List<XFile> _rasmlar = [];
  bool _saqlanmoqda = false;

  @override
  void dispose() {
    _sarlavha.dispose();
    _tavsif.dispose();
    super.dispose();
  }

  void _xabar(String matn) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(matn)));
  }

  Future<void> _rasmTanlash() async {
    final qolgan = _maxRasm - _rasmlar.length;
    if (qolgan <= 0) return _xabar("Ko'pi bilan $_maxRasm ta rasm qo'shish mumkin");
    final tanlangan = await ImagePicker().pickMultiImage(imageQuality: 80, limit: qolgan);
    if (tanlangan.isNotEmpty) setState(() => _rasmlar.addAll(tanlangan.take(qolgan)));
  }

  Future<void> _saqlash() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return _xabar('Avval tizimga kiring');
    setState(() => _saqlanmoqda = true);
    try {
      final m = await _client.from('master_profiles').select('id').eq('user_id', uid).maybeSingle();
      if (m == null) return _xabar("Avval usta profilini to'ldiring");
      final ms = DateTime.now().millisecondsSinceEpoch;
      final urls = <String>[];
      for (var i = 0; i < _rasmlar.length; i++) {
        final f = _rasmlar[i];
        final ext = f.name.contains('.') ? f.name.split('.').last.toLowerCase() : 'jpg';
        final yo = '$uid/${ms}_$i.$ext';
        await _client.storage.from(_bucket).uploadBinary(
              yo,
              await f.readAsBytes(),
              fileOptions: FileOptions(contentType: f.mimeType ?? 'image/jpeg'),
            );
        urls.add(_client.storage.from(_bucket).getPublicUrl(yo));
      }
      final item = await _client
          .from('portfolio_items')
          .insert({
            'master_profile_id': m['id'],
            'sarlavha': _sarlavha.text.trim(),
            'tavsif': _tavsif.text.trim().isEmpty ? null : _tavsif.text.trim(),
          })
          .select('id')
          .single();
      if (urls.isNotEmpty) {
        await _client.from('portfolio_images').insert([
          for (var i = 0; i < urls.length; i++)
            {'portfolio_item_id': item['id'], 'fayl_manzili': urls[i], 'tartib_raqami': i},
        ]);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _xabar('Saqlashda xato: $e');
    } finally {
      if (mounted) setState(() => _saqlanmoqda = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text("Yangi ish")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _sarlavha,
              decoration: const InputDecoration(labelText: 'Sarlavha', hintText: "Masalan: hammom to'liq ta'mirlandi"),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Majburiy maydon' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tavsif,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Tavsif', hintText: 'Qanday ish bajarilgani'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _saqlanmoqda ? null : _rasmTanlash,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_rasmlar.isEmpty ? "Rasmlar qo'shish" : '${_rasmlar.length} ta rasm (qo\'shish)'),
            ),
            if (_rasmlar.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _rasmlar.length; i++)
                    InputChip(
                      avatar: const Icon(Icons.image_outlined, size: 18),
                      label: Text(_rasmlar[i].name, overflow: TextOverflow.ellipsis),
                      onDeleted: _saqlanmoqda ? null : () => setState(() => _rasmlar.removeAt(i)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: r.ukk),
                onPressed: _saqlanmoqda ? null : _saqlash,
                child: Text(_saqlanmoqda ? 'Saqlanmoqda...' : 'Saqlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
