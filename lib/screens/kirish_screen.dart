import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

/// Maket: Kirish. Google bilan kirish -> /rol.
/// Kirish muvaffaqiyatli bo'lsa (signedIn), avtomatik Rol tanlashga o'tadi.
class KirishScreen extends StatefulWidget {
  const KirishScreen({super.key});

  @override
  State<KirishScreen> createState() => _KirishScreenState();
}

class _KirishScreenState extends State<KirishScreen> {
  StreamSubscription<AuthState>? _sub;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _sub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn && mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/rol', (_) => false);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'ustatop://login-callback',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kirishda xato: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    return Scaffold(
      backgroundColor: r.fon,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) => Opacity(
                        opacity: t,
                        child: Transform.translate(offset: Offset(0, 28 * (1 - t)), child: child),
                      ),
                      child: Image.asset('assets/images/kirish_logo.png', width: 260, height: 260, fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 32),
                    Text('Xush kelibsiz',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: r.matn)),
                    const SizedBox(height: 12),
                    Text(
                      'Ustalar va ish beruvchilarni bir joyda toping. Kirish uchun Gmail akkauntingizdan foydalaning.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, height: 1.5, color: r.matnYumshoq),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Material(
                  color: r.karta,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: r.ajratgich),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _busy ? null : _signInWithGoogle,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _GoogleG(),
                        const SizedBox(width: 12),
                        Text(
                          _busy ? 'Kutilmoqda...' : 'Google bilan kirish',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: r.matn),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 13, height: 1.5, color: r.matnYumshoq),
                  children: [
                    const TextSpan(text: 'Davom etish orqali siz '),
                    TextSpan(
                        text: 'Foydalanish shartlari',
                        style: TextStyle(color: r.ukk, fontWeight: FontWeight.w600)),
                    const TextSpan(text: ' va '),
                    TextSpan(
                        text: 'Maxfiylik siyosati',
                        style: TextStyle(color: r.ukk, fontWeight: FontWeight.w600)),
                    const TextSpan(text: 'ga rozilik bildirasiz.'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Google "G" belgisi (ranglarda), rasm faylisiz.
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        children: [
          TextSpan(text: 'G', style: TextStyle(color: Color(0xFF4285F4))),
        ],
      ),
    );
  }
}
