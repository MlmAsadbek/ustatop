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
  });

  final Color fon;
  final Color karta;
  final Color matn;
  final Color matnYumshoq;
  final Color ajratgich;
  final Color ukk;
}

const kunduzgi = Ranglar(
  fon: Color(0xFFF3F5FA),
  karta: Color(0xFFFFFFFF),
  matn: Color(0xFF0F1B3D),
  matnYumshoq: Color(0xFF5B6678),
  ajratgich: Color(0xFFE3E6EB),
  ukk: Color(0xFF2563EB),
);

const tungi = Ranglar(
  fon: Color(0xFF0B1220),
  karta: Color(0xFF16213A),
  matn: Color(0xFFE6EAF2),
  matnYumshoq: Color(0xFF9AA6B8),
  ajratgich: Color(0xFF22304A),
  ukk: Color(0xFF4C8DFF),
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
