/// Summani "6 000 000 so'm" ko'rinishida chiqaradi.
String pulFormat(num v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return "$b so'm";
}

/// Ish e'lonidagi narx matni: belgilangan bo'lsa summa, aks holda "Narx kelishiladi".
String narxMatni(Map<String, dynamic> ish) {
  final n = ish['narx'];
  if (ish['narx_turi'] == 'kelishiladi' || n == null) return 'Narx kelishiladi';
  return pulFormat(n is num ? n : (num.tryParse(n.toString()) ?? 0));
}
