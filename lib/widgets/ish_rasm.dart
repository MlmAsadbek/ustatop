import 'package:flutter/material.dart';

bool _videomi(String url) {
  final l = url.toLowerCase().split('?').first;
  return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.webm');
}

/// E'lon rasmi. Birinchi rasm ko'rsatiladi; faqat video bo'lsa belgi chiqadi.
class IshRasm extends StatelessWidget {
  const IshRasm({
    super.key,
    required this.urls,
    required this.height,
    required this.fon,
    required this.matn,
  });

  final List<String> urls;
  final double height;
  final Color fon;
  final Color matn;

  @override
  Widget build(BuildContext context) {
    final rasmlar = urls.where((u) => !_videomi(u)).toList();
    if (rasmlar.isNotEmpty) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: Image.network(
          rasmlar.first,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _bosh(Icons.broken_image_outlined, 'Rasm yuklanmadi'),
        ),
      );
    }
    if (urls.isNotEmpty) return _bosh(Icons.play_circle_outline, 'Video');
    return _bosh(null, 'Rasm yoki video');
  }

  Widget _bosh(IconData? belgi, String matnBelgi) {
    return Container(
      height: height,
      color: fon,
      alignment: Alignment.center,
      child: belgi == null
          ? Text(matnBelgi, style: TextStyle(color: matn, fontSize: 14))
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(belgi, size: 40, color: matn),
                const SizedBox(height: 4),
                Text(matnBelgi, style: TextStyle(color: matn, fontSize: 13)),
              ],
            ),
    );
  }
}
