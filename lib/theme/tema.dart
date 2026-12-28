import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Maketdan olingan ranglar: kunduzgi va tungi.
class Ranglar {
  const Ranglar({
    required this.fon,
    required this.karta,
    required this.matn,
    required this.matnYumshoq,
    required this.ajratgich,
    required this.ukk,
    required this.yashil,
    required this.yashilFon,
    required this.xavf,
    required this.xavfFon,
    required this.ogoh,
    required this.ogohFon,
  });

  final Color fon;
  final Color karta;
  final Color matn;
  final Color matnYumshoq;
  final Color ajratgich;
  final Color ukk;

  /// Muvaffaqiyat (tasdiqlangan, ochiq) va uning fon rangi.
  final Color yashil;
  final Color yashilFon;

  /// Xavf (rad etish, o'chirish) va uning fon rangi.
  final Color xavf;
  final Color xavfFon;

  /// Ogohlantirish (kutilmoqda, ish beruvchi kartasi) va uning fon rangi.
  final Color ogoh;
  final Color ogohFon;
}

const kunduzgi = Ranglar(
  fon: Color(0xFFF3F5FA),
  karta: Color(0xFFFFFFFF),
  matn: Color(0xFF0F1B3D),
  matnYumshoq: Color(0xFF5B6678),
  ajratgich: Color(0xFFE3E6EB),
  ukk: Color(0xFF2563EB),
  yashil: Color(0xFF16A36A),
  yashilFon: Color(0xFFE3F3EA),
  xavf: Color(0xFFD93636),
  xavfFon: Color(0xFFFDECEC),
  ogoh: Color(0xFFB45309),
  ogohFon: Color(0xFFFDF1E1),
);

const tungi = Ranglar(
  fon: Color(0xFF0B1220),
  karta: Color(0xFF16213A),
  matn: Color(0xFFE6EAF2),
  matnYumshoq: Color(0xFF9AA6B8),
  ajratgich: Color(0xFF22304A),
  ukk: Color(0xFF4C8DFF),
  yashil: Color(0xFF3DD39A),
  yashilFon: Color(0xFF17352B),
  xavf: Color(0xFFFF7A7A),
  xavfFon: Color(0xFF3A1E24),
  ogoh: Color(0xFFE8C48A),
  ogohFon: Color(0xFF3A2E1C),
);

/// Joriy mavzu. Boshlang'ich: kunduzgi (maketdagidek).
final ValueNotifier<ThemeMode> temaRejimi = ValueNotifier<ThemeMode>(ThemeMode.light);

Ranglar ranglarOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? tungi : kunduzgi;

Future<void> temaniYuklash() async {
  try {
    final p = await SharedPreferences.getInstance();
    temaRejimi.value = p.getBool('tungi') == true ? ThemeMode.dark : ThemeMode.light;
  } catch (_) {
    // Saqlangan mavzu o'qilmasa, kunduzgi qoladi.
  }
}

Future<void> temaniSaqlash(ThemeMode m) async {
  temaRejimi.value = m;
  try {
    final p = await SharedPreferences.getInstance();
    await p.setBool('tungi', m == ThemeMode.dark);
  } catch (_) {
    // Saqlanmasa ham ilova ishlayveradi.
  }
}

ThemeData temaYarat(Ranglar r, Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: r.ukk, brightness: b).copyWith(
    primary: r.ukk,
    surface: r.karta,
    onSurface: r.matn,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: r.fon,
    appBarTheme: AppBarTheme(backgroundColor: r.fon, foregroundColor: r.matn, elevation: 0),
    drawerTheme: DrawerThemeData(backgroundColor: r.karta),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: r.karta),
    dividerColor: r.ajratgich,
  );
}
