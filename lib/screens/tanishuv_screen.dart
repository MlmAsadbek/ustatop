import 'package:flutter/material.dart';

/// Maket: Tanishuv 1–3 (animatsiyali slaydlar). Oxirgi slayd -> /kirish.
class TanishuvScreen extends StatefulWidget {
  const TanishuvScreen({super.key});

  @override
  State<TanishuvScreen> createState() => _TanishuvScreenState();
}

class _TanishuvScreenState extends State<TanishuvScreen> {
  final _controller = PageController();
  int _index = 0;

  static const _slides = [
    ('Ustalar uchun ish', 'Kasbingizni ko\'rsating, portfolio yarating va yangi buyurtmalarni toping.'),
    ('Ish beruvchilar uchun usta', 'Ishingiz uchun tajribali ustani toping, profilini va sharhlarini ko\'ring.'),
    ('Ishonch va sharhlar', 'Ish tugagach ikki tomon sharh yozadi. Sharhlar ikkala tomon yozgandan keyin ko\'rinadi.'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      Navigator.of(context).pushReplacementNamed('/kirish');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pushReplacementNamed('/kirish'),
                child: const Text('O\'tkazib yuborish'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (final s in _slides)
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(s.$1, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          Text(s.$2, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  Container(
                    margin: const EdgeInsets.all(4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? Theme.of(context).colorScheme.primary : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_index == _slides.length - 1 ? 'Boshlash' : 'Keyingi'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
