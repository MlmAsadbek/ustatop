import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

/// Maket: Bildirishnomalar tabi. notifications jadvalidan (faqat o'zining).
class BildirishnomalarScreen extends StatefulWidget {
  const BildirishnomalarScreen({super.key});

  @override
  State<BildirishnomalarScreen> createState() => _BildirishnomalarScreenState();
}

class _BildirishnomalarScreenState extends State<BildirishnomalarScreen> {
  final _client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _royxat = _yuklash();
  String _filtr = 'Hammasi';

  static const _nomlar = {
    'yangi_ariza': 'Yangi ariza',
    'javob': 'Ariza javobi',
    'sharh': 'Yangi sharh',
    'buyurtma_holati': 'Buyurtma holati',
  };

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];
    final data = await _client
        .from('notifications')
        .select('id, turi, oqilgan, yaratilgan_vaqt')
        .eq('user_id', uid)
        .order('yaratilgan_vaqt', ascending: false)
        .limit(100);
    return List<Map<String, dynamic>>.from(data);
  }

  bool _mos(Map<String, dynamic> n) {
    final turi = n['turi'] as String;
    switch (_filtr) {
      case 'Arizalar':
        return turi.contains('ariza') || turi == 'javob';
      case 'Sharhlar':
        return turi.contains('sharh');
      default:
        return true;
    }
  }

  String _vaqt(String iso) {
    final t = DateTime.tryParse(iso)?.toLocal();
    if (t == null) return '';
    final farq = DateTime.now().difference(t);
    if (farq.inMinutes < 60) return '${farq.inMinutes} daqiqa oldin';
    if (farq.inHours < 24) return '${farq.inHours} soat oldin';
    return '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year}';
  }

  Future<void> _oqildi(Map<String, dynamic> n) async {
    if (n['oqilgan'] == true) return;
    try {
      await _client.from('notifications').update({'oqilgan': true}).eq('id', n['id']);
      setState(() => _royxat = _yuklash());
    } catch (_) {
      // O'qilgan belgisi saqlanmasa ham ro'yxat ishlayveradi.
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: r.karta,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Wrap(
            spacing: 8,
            children: [
              for (final f in ['Hammasi', 'Arizalar', 'Sharhlar'])
                ChoiceChip(
                  label: Text(f),
                  selected: _filtr == f,
                  selectedColor: r.ukk.withValues(alpha: 0.15),
                  onSelected: (_) => setState(() => _filtr = f),
                ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _royxat,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('Yuklab bo\'lmadi: ${snap.error}'));
              }
              final list = (snap.data ?? []).where(_mos).toList();
              if (list.isEmpty) {
                return Center(child: Text('Bildirishnomalar yo\'q', style: TextStyle(color: r.matnYumshoq)));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final n = list[i];
                  final yangi = n['oqilgan'] != true;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _oqildi(n),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: r.karta,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: r.ajratgich),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 6, right: 12),
                            decoration: BoxDecoration(
                              color: yangi ? r.ukk : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_nomlar[n['turi']] ?? (n['turi'] as String),
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: r.matn)),
                                const SizedBox(height: 6),
                                Text(_vaqt(n['yaratilgan_vaqt'] as String),
                                    style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
