import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';
import 'chat_screen.dart';

/// Xabarlar tabi: ariza qabul qilingan suhbatlar ro'yxati.
class XabarlarScreen extends StatefulWidget {
  const XabarlarScreen({super.key});

  @override
  State<XabarlarScreen> createState() => _XabarlarScreenState();
}

class _XabarlarScreenState extends State<XabarlarScreen> {
  final _client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _suhbatlar = _yuklash();

  String _empNomi(Map<String, dynamic>? e) {
    if (e == null) return '';
    if (e['turi'] == 'kompaniya') return (e['nomi'] ?? '') as String;
    return '${e['ism'] ?? ''} ${e['familiya'] ?? ''}'.trim();
  }

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final uid = _client.auth.currentUser?.id;
    final data = await _client
        .from('conversations')
        .select('id, yaratilgan_vaqt, applications(job_posts(sarlavha, employer_profiles(turi, ism, familiya, nomi, user_id)), master_profiles(ism, familiya, user_id))')
        .order('yaratilgan_vaqt', ascending: false);
    final natija = <Map<String, dynamic>>[];
    for (final c in List<Map<String, dynamic>>.from(data)) {
      final ariza = c['applications'] as Map<String, dynamic>?;
      final ish = ariza?['job_posts'] as Map<String, dynamic>?;
      final emp = ish?['employer_profiles'] as Map<String, dynamic>?;
      final mas = ariza?['master_profiles'] as Map<String, dynamic>?;
      final men_usta = mas?['user_id'] == uid;
      final boshqa = men_usta
          ? _empNomi(emp)
          : '${mas?['ism'] ?? ''} ${mas?['familiya'] ?? ''}'.trim();
      final oxirgi = await _client
          .from('messages')
          .select('matn')
          .eq('conversation_id', c['id'])
          .order('yuborilgan_vaqt', ascending: false)
          .limit(1)
          .maybeSingle();
      natija.add({
        'id': c['id'],
        'sarlavha': (ish?['sarlavha'] ?? 'Ish') as String,
        'boshqa': boshqa.isEmpty ? 'Suhbat' : boshqa,
        'oxirgi': (oxirgi?['matn'] ?? 'Suhbat boshlandi') as String,
      });
    }
    return natija;
  }

  Future<void> _yangilash() async {
    setState(() => _suhbatlar = _yuklash());
    await _suhbatlar;
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return RefreshIndicator(
      onRefresh: _yangilash,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _suhbatlar,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ListView(children: [
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text("Suhbatlarni yuklab bo'lmadi", textAlign: TextAlign.center,
                    style: TextStyle(color: r.matnYumshoq)),
              ),
            ]);
          }
          final royxat = snap.data ?? const [];
          if (royxat.isEmpty) {
            return ListView(children: [
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 56, color: r.matnYumshoq),
                    const SizedBox(height: 16),
                    Text("Hozircha xabarlar yo'q",
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: r.matn)),
                    const SizedBox(height: 8),
                    Text('Ariza qabul qilinganda suhbat shu yerda ochiladi.',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: r.matnYumshoq)),
                  ],
                ),
              ),
            ]);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: royxat.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final s = royxat[i];
              final ism = s['boshqa'] as String;
              return Material(
                color: r.karta,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: r.ajratgich),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: r.ukk,
                    child: Text(ism.isEmpty ? '?' : ism[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(ism, style: TextStyle(fontWeight: FontWeight.w700, color: r.matn)),
                  subtitle: Text('${s['sarlavha']} · ${s['oxirgi']}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: r.matnYumshoq)),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChatScreen(conversationId: s['id'] as String, title: ism),
                  )),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
