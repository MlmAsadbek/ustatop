import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';
import 'profil_tab.dart';

/// Maket: Kategoriya. usta=true: "Qaysi kasbda ishlaysiz?" -> ishlar.
/// usta=false: "Qanday usta kerak?" -> ustalar.
class KategoriyaScreen extends StatelessWidget {
  const KategoriyaScreen({super.key, required this.usta});

  final bool usta;

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final data = await Supabase.instance.client.from('categories').select('id, nomi').order('nomi');
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(usta ? 'Qaysi kasbda ishlaysiz?' : 'Qanday usta kerak?')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _yuklash(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Yuklab bo\'lmadi: ${snap.error}'));
          }
          final list = snap.data ?? [];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final k = list[i];
              return Container(
                decoration: BoxDecoration(
                  color: r.karta,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: r.ajratgich),
                ),
                child: ListTile(
                  title: Text(k['nomi'] as String, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: r.matn)),
                  trailing: Icon(Icons.chevron_right, color: r.matnYumshoq),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => usta
                          ? KategoriyaIshlari(categoryId: k['id'] as String, nomi: k['nomi'] as String)
                          : KategoriyaUstalari(categoryId: k['id'] as String, nomi: k['nomi'] as String),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Shu kasbdagi ustalar ro'yxati (qidiruvda ko'rinadiganlar).
class KategoriyaUstalari extends StatelessWidget {
  const KategoriyaUstalari({super.key, required this.categoryId, required this.nomi});

  final String categoryId;
  final String nomi;

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final data = await Supabase.instance.client
        .from('master_categories')
        .select('master_profiles(id, user_id, ism, familiya, tajriba_yili, reyting_ball)')
        .eq('category_id', categoryId);
    return [
      for (final row in data)
        if (row['master_profiles'] != null) Map<String, dynamic>.from(row['master_profiles'] as Map),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(nomi)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _yuklash(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Yuklab bo\'lmadi: ${snap.error}'));
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return Center(child: Text('Bu kasbda hali ustalar yo\'q', style: TextStyle(color: r.matnYumshoq)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final m = list[i];
              final ism = '${m['ism']} ${m['familiya']}';
              final reyting = m['reyting_ball'];
              return Container(
                decoration: BoxDecoration(
                  color: r.karta,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: r.ajratgich),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: r.ukk.withValues(alpha: 0.15),
                    child: Text(ism.isNotEmpty ? ism[0].toUpperCase() : 'U', style: TextStyle(color: r.ukk)),
                  ),
                  title: Text(ism, style: TextStyle(fontWeight: FontWeight.w700, color: r.matn)),
                  subtitle: Text(
                    [
                      if (m['tajriba_yili'] != null) '${m['tajriba_yili']} yil tajriba',
                      if (reyting != null) 'Reyting $reyting',
                    ].join(' · '),
                    style: TextStyle(color: r.matnYumshoq),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text(ism)),
                        body: ProfilTab(userId: m['user_id'] as String),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Shu kasbdagi ochiq e'lonlar ro'yxati.
class KategoriyaIshlari extends StatelessWidget {
  const KategoriyaIshlari({super.key, required this.categoryId, required this.nomi});

  final String categoryId;
  final String nomi;

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final data = await Supabase.instance.client
        .from('job_posts')
        .select('id, sarlavha, narx_turi, narx, muddat, regions!hudud_id(nomi)')
        .eq('category_id', categoryId)
        .eq('holat', 'ochiq')
        .order('yaratilgan_vaqt', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(nomi)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _yuklash(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Yuklab bo\'lmadi: ${snap.error}'));
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return Center(child: Text('Bu kasbda hali e\'lonlar yo\'q', style: TextStyle(color: r.matnYumshoq)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final ish = list[i];
              final hudud = (ish['regions'] as Map?)?['nomi'] ?? '';
              final narx = ish['narx_turi'] == 'kelishiladi' ? 'Narx kelishiladi' : '${ish['narx']} so\'m';
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: r.karta,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: r.ajratgich),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ish['sarlavha'] as String,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.matn)),
                    const SizedBox(height: 6),
                    Text('$hudud${ish['muddat'] != null ? ' · Muddat ${ish['muddat']}' : ''}',
                        style: TextStyle(fontSize: 13, color: r.matnYumshoq)),
                    const SizedBox(height: 6),
                    Text(narx, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: r.matn)),
                    const SizedBox(height: 6),
                    Text('Ariza yuborish uchun Ishlar bo\'limiga o\'ting',
                        style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
