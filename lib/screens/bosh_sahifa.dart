import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'kategoriya_screen.dart';

/// Maket: Bosh sahifa (Asosiy tab). Kunduzgi va tungi ranglar maketdan olingan.
class BoshSahifa extends StatefulWidget {
  const BoshSahifa({super.key});

  @override
  State<BoshSahifa> createState() => _BoshSahifaState();
}

/// Mavzuga bog'liq ranglar (kunduzgi / tungi).
class _P {
  _P(bool tungi)
      : fon = _c(tungi, const Color(0xFFF3F5FA), const Color(0xFF262C38)),
        oqKarta = _c(tungi, Colors.white, const Color(0xFF303846)),
        matn = _c(tungi, const Color(0xFF0F1B3D), const Color(0xFFE4E8EE)),
        matnYumshoq = _c(tungi, const Color(0xFF3B4F8A), const Color(0xFFC3CDE0)),
        matnKichik = _c(tungi, const Color(0xFF5B6678), const Color(0xFFAEB7C6)),
        heroFon = const Color(0xFF1F2530),
        platforma = _c(tungi, const Color(0xFFE6EDFD), const Color(0xFF3A4456)),
        usta = _c(tungi, const Color(0xFFE6EEFD), const Color(0xFF3A4456)),
        ish = _c(tungi, const Color(0xFFFDF1E1), const Color(0xFF443B33)),
        ishonch = _c(tungi, const Color(0xFFE3F3EA), const Color(0xFF334540)),
        rasmFon = _c(tungi, const Color(0xFFE3E6EB), const Color(0xFF444D5E)),
        tugma = _c(tungi, Colors.white, const Color(0xFF303846)),
        ikonka = _c(tungi, const Color(0xFF273449), const Color(0xFFE4E8EE)),
        ikonkaFon = _c(tungi, Colors.white, const Color(0xFF303846));

  static Color _c(bool t, Color light, Color dark) => t ? dark : light;

  final Color fon;
  final Color oqKarta;
  final Color matn;
  final Color matnYumshoq;
  final Color matnKichik;
  final Color heroFon;
  final Color platforma;
  final Color usta;
  final Color ish;
  final Color ishonch;
  final Color rasmFon;
  final Color tugma;
  final Color ikonka;
  final Color ikonkaFon;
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

  void _kategoriya(BuildContext context, bool usta) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => KategoriyaScreen(usta: usta)));
  }

  void _tezOrada(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bu bo\'lim tez orada')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tungi = Theme.of(context).brightness == Brightness.dark;
    final p = _P(tungi);
    final ukk = tungi ? const Color(0xFF8DB4F5) : const Color(0xFF2563EB);

    return Container(
      color: p.fon,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                Material(
                  color: p.ikonkaFon,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(Icons.menu, color: p.ikonka),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text('USTATOP',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.matn)),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: p.oqKarta, borderRadius: BorderRadius.circular(28)),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: ColoredBox(
                        color: p.heroFon,
                        child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _Karta(
                    fon: p.platforma,
                    onTap: () => _tezOrada(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Yagona platforma',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.matn)),
                              const SizedBox(height: 4),
                              Text('Kasbiy profil · Ish topish · Ishchi topish · Ishonch',
                                  style: TextStyle(fontSize: 13, color: p.matnYumshoq)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: p.ikonka),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      Expanded(
                        child: _KategoriyaKarta(
                          title: 'USTALAR',
                          subtitle: 'Profil va portfolio',
                          image: 'assets/images/kask.png',
                          imageWidth: 96,
                          fon: p.usta,
                          matn: p.matn,
                          matnYumshoq: p.matnYumshoq,
                          tugma: p.tugma,
                          strelka: ukk,
                          onTap: () => _kategoriya(context, true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KategoriyaKarta(
                          title: 'ISH\nBERUVCHILAR',
                          subtitle: 'Obyekt va buyurtmalar',
                          image: 'assets/images/emblema.png',
                          imageWidth: 104,
                          fon: p.ish,
                          matn: p.matn,
                          matnYumshoq: p.matnYumshoq,
                          tugma: p.tugma,
                          strelka: p.ikonka,
                          onTap: () => _kategoriya(context, false),
                        ),
                      ),
                    ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Icon(Icons.people_alt_outlined, color: ukk, size: 34),
                  const SizedBox(height: 2),
                  Text('O\'zaro ish va hamkorlik',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.matn)),
                  const SizedBox(height: 14),
                  _Karta(
                    fon: p.ishonch,
                    onTap: () => _tezOrada(context),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user, color: Color(0xFF16A36A), size: 44),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ikki tomonlama ishonch tizimi',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.matn)),
                              const SizedBox(height: 4),
                              Text('Tasdiqlangan ishlar · Reyting · Sharhlar',
                                  style: TextStyle(fontSize: 13, color: p.matnYumshoq)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: p.ikonka),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
              child: Text('Yangi ishlar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.matn)),
            ),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: _ishlar,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('Yuklab bo\'lmadi: ${snap.error}',
                        style: const TextStyle(color: Colors.redAccent)),
                  );
                }
                final ishlar = snap.data ?? [];
                if (ishlar.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('Hozircha e\'lonlar yo\'q', style: TextStyle(color: p.matnKichik)),
                  );
                }
                return Column(children: [for (final i in ishlar) _IshKarta(ish: i, p: p)]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Karta extends StatelessWidget {
  const _Karta({required this.fon, required this.onTap, required this.child});

  final Color fon;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fon,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(18), child: child),
      ),
    );
  }
}

class _KategoriyaKarta extends StatelessWidget {
  const _KategoriyaKarta({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.imageWidth,
    required this.fon,
    required this.matn,
    required this.matnYumshoq,
    required this.tugma,
    required this.strelka,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final double imageWidth;
  final Color fon;
  final Color matn;
  final Color matnYumshoq;
  final Color tugma;
  final Color strelka;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fon,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 22, 8, 18),
          child: Column(
            children: [
              Image.asset(image, width: imageWidth, fit: BoxFit.contain),
              const SizedBox(height: 10),
              Text(title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: matn)),
              const SizedBox(height: 4),
              Text(subtitle,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: matnYumshoq)),
              const Spacer(),
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: tugma, shape: BoxShape.circle),
                child: Icon(Icons.arrow_forward, size: 18, color: strelka),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IshKarta extends StatelessWidget {
  const _IshKarta({required this.ish, required this.p});

  final Map<String, dynamic> ish;
  final _P p;

  @override
  Widget build(BuildContext context) {
    final hudud = (ish['regions'] as Map?)?['nomi'] as String?;
    final narx = ish['narx_turi'] == 'kelishiladi' ? 'Narx kelishiladi' : '${ish['narx']} so\'m';
    final detail = [
      if (hudud != null) hudud,
      if (ish['muddat'] != null) 'Muddat ${ish['muddat']}',
      narx,
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: p.oqKarta, borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 140,
            color: p.rasmFon,
            alignment: Alignment.center,
            child: Text('Rasm yoki video', style: TextStyle(color: p.matnKichik, fontSize: 14)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ish['sarlavha'] as String,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.matn)),
                const SizedBox(height: 4),
                Text(detail, style: TextStyle(fontSize: 13, color: p.matnKichik)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
