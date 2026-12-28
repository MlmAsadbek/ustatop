import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

/// Arizalar ro'yxati.
/// usta: o'z arizalari va ularning holati.
/// ish beruvchi: o'z e'lonlariga kelgan arizalar; Qabul / Rad tugmalari.
class ArizalarScreen extends StatefulWidget {
  const ArizalarScreen({super.key, required this.usta});

  final bool usta;

  @override
  State<ArizalarScreen> createState() => _ArizalarScreenState();
}

class _ArizalarScreenState extends State<ArizalarScreen> {
  final _client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _royxat = _yuklash();
  final Set<String> _band = {};

  Future<List<Map<String, dynamic>>> _yuklash() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];

    if (widget.usta) {
      final m = await _client.from('master_profiles').select('id').eq('user_id', uid).maybeSingle();
      final mid = m?['id'] as String?;
      if (mid == null) return [];
      final data = await _client
          .from('applications')
          .select('id, holat, yaratilgan_vaqt, taklif_narx, job_posts(sarlavha)')
          .eq('master_profile_id', mid)
          .order('yaratilgan_vaqt', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    }

    // RLS o'zi faqat shu ish beruvchining e'lonlariga kelgan arizalarni qaytaradi
    final data = await _client
        .from('applications')
        .select(
          'id, holat, yaratilgan_vaqt, taklif_narx, taklif_muddat, '
          'job_posts(sarlavha), master_profiles(ism, familiya, reyting_ball)',
        )
        .order('yaratilgan_vaqt', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  void _xabar(String matn) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(matn)));
  }

  Future<void> _javob(String id, bool qabul) async {
    setState(() => _band.add(id));
    try {
      await _client.rpc('ariza_javob', params: {'p_ariza': id, 'p_qabul': qabul});
      _xabar(qabul ? 'Ariza qabul qilindi. Suhbat ochildi.' : 'Ariza rad etildi.');
      if (mounted) {
        setState(() {
          _royxat = _yuklash();
        });
      }
    } on PostgrestException catch (e) {
      _xabar(e.message);
    } finally {
      if (mounted) setState(() => _band.remove(id));
    }
  }

  String _holatMatn(String h) => switch (h) {
        'kutilmoqda' => 'Kutilmoqda',
        'qabul_qilingan' => 'Qabul qilingan',
        'rad_etilgan' => 'Rad etilgan',
        'bekor_qilingan' => 'Bekor qilingan',
        _ => h,
      };

  String _pul(num v) {
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return "$b so'm";
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    final sarlavha = widget.usta ? 'Mening arizalarim' : 'Kelgan arizalar';

    return Scaffold(
      backgroundColor: r.fon,
      appBar: AppBar(
        title: Text(sarlavha),
        backgroundColor: r.fon,
        foregroundColor: r.matn,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _royxat = _yuklash());
          await _royxat;
        },
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _royxat,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Yuklab bo\'lmadi. Qayta urinib ko\'ring.',
                      style: TextStyle(color: r.matnYumshoq), textAlign: TextAlign.center),
                ),
              ]);
            }
            final list = snap.data ?? [];
            if (list.isEmpty) {
              return ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text(
                    widget.usta ? 'Hali ariza yubormagansiz' : 'Hali ariza kelmagan',
                    style: TextStyle(color: r.matnYumshoq, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                ),
              ]);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _karta(r, list[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _karta(Ranglar r, Map<String, dynamic> a) {
    final id = a['id'] as String;
    final holat = a['holat'] as String? ?? '';
    final ish = (a['job_posts'] as Map?)?['sarlavha'] as String? ?? 'E\'lon';
    final narx = a['taklif_narx'] as num?;
    final kutilmoqda = holat == 'kutilmoqda';
    final holatRang = switch (holat) {
      'qabul_qilingan' => r.ukk,
      'rad_etilgan' => Colors.redAccent,
      _ => r.matnYumshoq,
    };

    final usta = a['master_profiles'] as Map?;
    final ustaIsm = usta == null
        ? 'Usta'
        : '${usta['ism'] ?? ''} ${usta['familiya'] ?? ''}'.trim();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: r.karta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: r.ajratgich),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(ish,
                    style: TextStyle(color: r.matn, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              Text(_holatMatn(holat),
                  style: TextStyle(color: holatRang, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 6),
          if (!widget.usta) ...[
            Text(ustaIsm, style: TextStyle(color: r.matnYumshoq, fontSize: 13)),
            const SizedBox(height: 4),
          ],
          if (narx != null)
            Text('Taklif: ${_pul(narx)}', style: TextStyle(color: r.matnYumshoq, fontSize: 13)),
          if (!widget.usta && kutilmoqda) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _band.contains(id) ? null : () => _javob(id, false),
                    child: const Text('Rad etish'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _band.contains(id) ? null : () => _javob(id, true),
                    child: const Text('Qabul qilish'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
