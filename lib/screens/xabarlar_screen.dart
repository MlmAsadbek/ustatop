import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Maket: Xabarlar tabi. Suhbatlar ariza qabul qilingach ochiladi (keyingi bosqich).
class XabarlarScreen extends StatelessWidget {
  const XabarlarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline, size: 56, color: r.matnYumshoq),
            const SizedBox(height: 16),
            Text('Hozircha xabarlar yo\'q',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: r.matn)),
            const SizedBox(height: 8),
            Text(
              'Ariza qabul qilinganda suhbat shu yerda ochiladi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: r.matnYumshoq),
            ),
          ],
        ),
      ),
    );
  }
}
