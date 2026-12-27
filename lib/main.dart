import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'theme/tema.dart';
import 'screens/tanishuv_screen.dart';
import 'screens/kirish_screen.dart';
import 'screens/rol_tanlash_screen.dart';
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  await temaniYuklash();
  runApp(const UstatopApp());
}

class UstatopApp extends StatelessWidget {
  const UstatopApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = Supabase.instance.client.auth.currentSession != null;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaRejimi,
      builder: (context, mode, _) => MaterialApp(
      title: 'USTATOP',
      debugShowCheckedModeBanner: false,
      theme: temaYarat(kunduzgi, Brightness.light),
      darkTheme: temaYarat(tungi, Brightness.dark),
      themeMode: mode,
      home: loggedIn ? const MainScreen() : const TanishuvScreen(),
      routes: {
        '/kirish': (_) => const KirishScreen(),
        '/rol': (_) => const RolTanlashScreen(),
        '/main': (_) => const MainScreen(),
      },
    ),
    );
  }
}
