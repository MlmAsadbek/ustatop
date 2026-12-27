import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Maket: Bosh sahifa (Asosiy tab). Ranglar va o'lchamlar maketdan olingan.
class BoshSahifa extends StatefulWidget {
  const BoshSahifa({super.key});

  @override
  State<BoshSahifa> createState() => _BoshSahifaState();
}

const _fon = Color(0xFFF3F5FA);
const _matn = Color(0xFF0F1B3D);
const _matnYumshoq = Color(0xFF3B4F8A);
const _ikki = Color(0xFF2563EB);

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

  void _tezOrada(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bu bo\'lim tez orada')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _fon,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // Header: menyu tugmasi + USTATOP
            Row(
              children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _tezOrada(context),
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(Icons.menu, color: Color(0xFF273449)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Text('USTATOP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _matn)),
              ],
            ),
            const SizedBox(height: 16),

            // Asosiy oq karta: hero + tagline + kategoriyalar + ishonch
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: ColoredBox(
                        color: const Color(0xFF0B1A3A),
                        child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _TaglineKarta(onTap: () => _tezOrada(context)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _KategoriyaKarta(
                          title: 'USTALAR',
                          subtitle: 'Profil va portfolio',
                          image: 'assets/images/kask.png',
                          imageWidth: 96,
                          color: const Color(0xFFE6EEFD),
                          arrowColor: _ikki,
                          onTap: () => _tezOrada(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KategoriyaKarta(
                          title: 'ISH BERUVCHILAR',
                          subtitle: 'Obyekt va buyurtmalar',
                          image: 'assets/images/emblema.png',
                          imageWidth: 104,
                          color: const Color(0xFFFDF1E1),
                          arrowColor: _matn,
                          onTap: () => _tezOrada(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Icon(Icons.people_alt_outlined, color: _ikki, size: 34),
                  const SizedBox(height: 2),
                  const Text(
                    'O\'zaro ish va hamkorlik',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _matn),
                  ),
                  const SizedBox(height: 14),
                  _IshonchKarta(onTap: () => _tezOrada(context)),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(4, 20, 4, 10),
              child: Text('Yangi ishlar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _matn)),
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
                    child: Text('Yuklab bo\'lmadi: ${snap.error}', style: const TextStyle(color: Colors.redAccent)),
                  );
                }
                final ishlar = snap.data ?? [];
                if (ishlar.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Hozircha e\'lonlar yo\'q', style: TextStyle(color: _matnYumshoq)),
                  );
                }
                return Column(children: [for (final i in ishlar) _IshKarta(ish: i)]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TaglineKarta extends StatelessWidget {
  const _TaglineKarta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFE6EDFD),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yagona platforma', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _matn)),
                    SizedBox(height: 4),
                    Text(
                      'Kasbiy profil · Ish topish · Ishchi topish · Ishonch',
                      style: TextStyle(fontSize: 13, color: _matnYumshoq),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Color(0xFF273449)),
            ],
          ),
        ),
      ),
    );
  }
}

class _IshonchKarta extends StatelessWidget {
  const _IshonchKarta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFE3F3EA),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(Icons.verified_user, color: Color(0xFF16A36A), size: 44),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ikki tomonlama ishonch tizimi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _matn)),
                    SizedBox(height: 4),
                    Text('Tasdiqlangan ishlar · Reyting · Sharhlar',
                        style: TextStyle(fontSize: 13, color: Color(0xFF4B5B57))),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Color(0xFF273449)),
            ],
          ),
        ),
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
    required this.color,
    required this.arrowColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final double imageWidth;
  final Color color;
  final Color arrowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 22, 12, 18),
          child: Column(
            children: [
              Image.asset(image, width: imageWidth, fit: BoxFit.contain),
              const SizedBox(height: 10),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _matn)),
              const SizedBox(height: 4),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: _matnYumshoq)),
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(Icons.arrow_forward, size: 18, color: arrowColor),
              ),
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
    final narx = ish['narx_turi'] == 'kelishiladi' ? 'Narx kelishiladi' : '${ish['narx']} so\'m';
    final detail = [
      if (hudud != null) hudud,
      if (ish['muddat'] != null) 'Muddat ${ish['muddat']}',
      narx,
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 140,
            color: const Color(0xFFE3E6EB),
            alignment: Alignment.center,
            child: const Text('Rasm yoki video', style: TextStyle(color: Color(0xFF5B6678), fontSize: 14)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ish['sarlavha'] as String,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _matn)),
                const SizedBox(height: 4),
                Text(detail, style: const TextStyle(fontSize: 13, color: Color(0xFF5B6678))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
