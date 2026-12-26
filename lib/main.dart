import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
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
  runApp(const UstatopApp());
}

class UstatopApp extends StatelessWidget {
  const UstatopApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = Supabase.instance.client.auth.currentSession != null;
    return MaterialApp(
      title: 'USTATOP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2563EB),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: loggedIn ? const MainScreen() : const TanishuvScreen(),
      routes: {
        '/kirish': (_) => const KirishScreen(),
        '/rol': (_) => const RolTanlashScreen(),
        '/main': (_) => const MainScreen(),
      },
    );
  }
}
