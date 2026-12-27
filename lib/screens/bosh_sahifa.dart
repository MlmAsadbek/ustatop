import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Maket: Bosh sahifa (kunduzgi). Yangi ishlar ro'yxati Supabase'dan olinadi.
class BoshSahifa extends StatefulWidget {
  const BoshSahifa({super.key});

  @override
  State<BoshSahifa> createState() => _BoshSahifaState();
}

class _BoshSahifaState extends State<BoshSahifa> {
  late final Future<List<Map<String, dynamic>>> _ishlar = _yuklash();

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final data = await Supabase.instance.client
        .from('job_posts')
        .select('id, sarlavha, narx_turi, narx, muddat, regions!hudud_id(nomi)')
        .eq('holat', 'ochiq')
        .order('yaratilgan_vaqt', ascending: false)
        .limit(10);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF0B1A3A),
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                Text('USTATOP', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('Yagona platforma', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'Kasbiy profil · Ish topish · Ishchi topish · Ishonch',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _KategoriyaKarta(
                title: 'USTALAR',
                subtitle: 'Profil va portfolio',
                icon: Icons.build,
                color: const Color(0xFFE6EEFD),
                onTap: () => _tezOrada(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KategoriyaKarta(
                title: 'ISH BERUVCHILAR',
                subtitle: 'Obyekt va buyurtmalar',
                icon: Icons.business_center,
                color: const Color(0xFFFDF1E1),
                onTap: () => _tezOrada(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          color: const Color(0xFFE3F3EA),
          child: ListTile(
            leading: const Icon(Icons.verified_user, color: Color(0xFF16A36A), size: 36),
            title: const Text('Ikki tomonlama ishonch tizimi', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Tasdiqlangan ishlar · Reyting · Sharhlar'),
            onTap: () => _tezOrada(context),
          ),
        ),
        const SizedBox(height: 20),
        Text('Yangi ishlar', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _ishlar,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
            }
            if (snap.hasError) {
              return Text('Yuklab bo\'lmadi: ${snap.error}', style: TextStyle(color: scheme.error));
            }
            final ishlar = snap.data ?? [];
            if (ishlar.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Hozircha e\'lonlar yo\'q'),
              );
            }
            return Column(
              children: [for (final i in ishlar) _IshKarta(ish: i)],
            );
          },
        ),
      ],
    );
  }

  void _tezOrada(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bu bo\'lim tez orada')),
    );
  }
}

class _KategoriyaKarta extends StatelessWidget {
  const _KategoriyaKarta({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, size: 40, color: const Color(0xFF0F1B3D)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _IshKarta extends StatelessWidget {
  const _IshKarta({required this.ish});

  final Map<String, dynamic> ish;

  @override
  Widget build(BuildContext context) {
    final hudud = (ish['regions'] as Map?)?['nomi'] as String?;
    final narx = ish['narx_turi'] == 'kelishiladi'
        ? 'Narx kelishiladi'
        : '${ish['narx']} so\'m';
    final detail = [
      if (hudud != null) hudud,
      if (ish['muddat'] != null) 'Muddat ${ish['muddat']}',
      narx,
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        title: Text(ish['sarlavha'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(detail),
        ),
      ),
    );
  }
}
