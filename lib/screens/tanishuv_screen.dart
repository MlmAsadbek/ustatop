import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Maket: Tanishuv 1–3 (slaydlar, mockup kartalari bilan). Oxirgi slayd -> /kirish.
class TanishuvScreen extends StatefulWidget {
  const TanishuvScreen({super.key});

  @override
  State<TanishuvScreen> createState() => _TanishuvScreenState();
}

class _TanishuvScreenState extends State<TanishuvScreen> {
  final _controller = PageController();
  int _index = 0;

  static const _sarlavhalar = [
    'Ustalar uchun ish',
    'Ish beruvchilar uchun usta',
    'Ishonch va sharhlar',
  ];
  static const _matnlar = [
    'Kasbingizni ko\'rsating, portfolio yarating va yangi buyurtmalarni toping.',
    'Ishingiz uchun tajribali ustani toping, profilini va sharhlarini ko\'ring.',
    'Ish tugagach ikki tomon sharh yozadi. Sharhlar ikkala tomon yozgandan keyin ko\'rinadi.',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _kirish() => Navigator.of(context).pushReplacementNamed('/kirish');

  void _keyingi() {
    if (_index < _sarlavhalar.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      _kirish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    final tungi = Theme.of(context).brightness == Brightness.dark;
    final oxirgi = _index == _sarlavhalar.length - 1;

    return Scaffold(
      backgroundColor: r.fon,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: tungi ? 'Kunduzgi rejim' : 'Tungi rejim',
                  onPressed: () => temaniSaqlash(tungi ? ThemeMode.light : ThemeMode.dark),
                  icon: Icon(tungi ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: r.matnYumshoq),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _kirish,
                  child: Text('O\'tkazib yuborish', style: TextStyle(color: r.matnYumshoq, fontSize: 15)),
                ),
              ],
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (var i = 0; i < _sarlavhalar.length; i++)
                    _Slayd(
                      index: i,
                      tungi: tungi,
                      r: r,
                      sarlavha: _sarlavhalar[i],
                      matn: _matnlar[i],
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _sarlavhalar.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? r.ukk : r.ajratgich,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: r.ukk,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _keyingi,
                  child: Text(oxirgi ? 'Boshlash' : 'Keyingi'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slayd extends StatelessWidget {
  const _Slayd({
    required this.index,
    required this.tungi,
    required this.r,
    required this.sarlavha,
    required this.matn,
  });

  final int index;
  final bool tungi;
  final Ranglar r;
  final String sarlavha;
  final String matn;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ClipRect(
            child: Stack(
              children: [
                const Positioned(top: -100, left: -60, child: _Blob(size: 250, color: Color(0xFF16A36A))),
                const Positioned(bottom: -120, right: -70, child: _Blob(size: 230, color: Color(0xFF2563EB))),
                Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(index),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(offset: Offset(0, 28 * (1 - t)), child: child),
              ),
              child: SizedBox(
                width: 300,
                child: switch (index) {
                  0 => _IshKarta(r: r, tungi: tungi),
                  1 => _UstaKarta(r: r, tungi: tungi),
                  _ => _IshonchKarta(r: r, tungi: tungi),
                },
              ),
            ),
          ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
          child: Column(
            children: [
              Text(sarlavha,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: r.matn)),
              const SizedBox(height: 12),
              Text(matn,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, height: 1.5, color: r.matnYumshoq)),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

Color _c(bool tungi, Color light, Color dark) => tungi ? dark : light;

class _Mock extends StatelessWidget {
  const _Mock({required this.r, required this.tungi, required this.child, this.pill, this.pillSolda = false});

  final Ranglar r;
  final bool tungi;
  final Widget child;
  final Widget? pill;
  final bool pillSolda;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: r.karta,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: tungi ? 0.5 : 0.2), blurRadius: 30, offset: const Offset(0, 14))],
          ),
          child: child,
        ),
        if (pill != null)
          Positioned(
            top: -22,
            left: pillSolda ? -12 : null,
            right: pillSolda ? null : -14,
            child: pill!,
          ),
      ],
    );
  }
}

Widget _pill(Ranglar r, String matn, Color dot) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: r.karta,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(matn, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: r.matn)),
        ],
      ),
    );

class _IshKarta extends StatelessWidget {
  const _IshKarta({required this.r, required this.tungi});

  final Ranglar r;
  final bool tungi;

  @override
  Widget build(BuildContext context) {
    return _Mock(
      r: r,
      tungi: tungi,
      pill: _pill(r, 'Yangi ish', const Color(0xFF16A36A)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _c(tungi, const Color(0xFFE6EEFD), const Color(0xFF1B2B4D)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.build, color: r.ukk, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Santexnik: hammom',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: r.matn)),
                    const SizedBox(height: 3),
                    Text('Toshkent · Muddat 2 hafta', style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: r.ajratgich))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('2 000 000 so\'m', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: r.matn)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(color: r.ukk, borderRadius: BorderRadius.circular(10)),
                  child: const Text('Ariza yuborish',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UstaKarta extends StatelessWidget {
  const _UstaKarta({required this.r, required this.tungi});

  final Ranglar r;
  final bool tungi;

  @override
  Widget build(BuildContext context) {
    return _Mock(
      r: r,
      tungi: tungi,
      pill: _pill(r, '2 ta yangi ariza', const Color(0xFFF59E0B)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _c(tungi, const Color(0xFFFDF1E1), const Color(0xFF3A2E1C)),
                  shape: BoxShape.circle,
                ),
                child: Text('AK',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _c(tungi, const Color(0xFFB45309), const Color(0xFFE8C48A)))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aziz Karimov', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: r.matn)),
                    const SizedBox(height: 3),
                    Text('Santexnik · 5 yil tajriba', style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: r.ajratgich))),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  const Padding(
                    padding: EdgeInsets.only(right: 2),
                    child: Icon(Icons.star, size: 16, color: Color(0xFFF59E0B)),
                  ),
                const SizedBox(width: 6),
                Text('4.8', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: r.matn)),
                const SizedBox(width: 4),
                Text('(23 baho)', style: TextStyle(fontSize: 12, color: r.matnYumshoq)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IshonchKarta extends StatelessWidget {
  const _IshonchKarta({required this.r, required this.tungi});

  final Ranglar r;
  final bool tungi;

  @override
  Widget build(BuildContext context) {
    final yashil = _c(tungi, const Color(0xFFE3F3EA), const Color(0xFF17352B));
    return _Mock(
      r: r,
      tungi: tungi,
      pillSolda: true,
      pill: _FloatingPill(child: _ishonchPill(r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Reveal(
            delay: const Duration(milliseconds: 300),
            child: _satr(r, 'Ish beruvchi sharh yozdi', yashil, const Color(0xFF16A36A), Icons.check),
          ),
          const SizedBox(height: 14),
          _Reveal(
            delay: const Duration(milliseconds: 600),
            child: _satr(r, 'Usta sharh yozdi', yashil, const Color(0xFF16A36A), Icons.check),
          ),
          const SizedBox(height: 14),
          _Reveal(
            delay: const Duration(milliseconds: 900),
            child: Container(
              padding: const EdgeInsets.only(top: 14),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: r.ajratgich))),
              child: _satr(r, 'Sharhlar ochildi', r.ukk, r.ukk, Icons.lock_outline, bold: true, iconColor: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _satr(Ranglar r, String matn, Color fon, Color rang, IconData icon,
      {bool bold = false, Color? iconColor}) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: fon, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: iconColor ?? rang),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(matn,
              style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: r.matn)),
        ),
      ],
    );
  }
}

Widget _ishonchPill(Ranglar r) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: r.karta,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shield_outlined, size: 14, color: Color(0xFF16A36A)),
          const SizedBox(width: 6),
          Text('Ishonch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: r.matn)),
        ],
      ),
    );

/// Yuqoriga-pastga suzib yuradigan belgi (maketdagi "float" animatsiyasi).
class _FloatingPill extends StatefulWidget {
  const _FloatingPill({required this.child});

  final Widget child;

  @override
  State<_FloatingPill> createState() => _FloatingPillState();
}

class _FloatingPillState extends State<_FloatingPill> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -8 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Ketma-ket paydo bo'lish animatsiyasi (maketdagi "rise" + kechikish).
class _Reveal extends StatefulWidget {
  const _Reveal({required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Fondagi yumshoq doira (maketdagi "fadeIn" fon elementlari).
class _Blob extends StatefulWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  State<_Blob> createState() => _BlobState();
}

class _BlobState extends State<_Blob> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withValues(alpha: 0.12)),
      ),
    );
  }
}
