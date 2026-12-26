import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Maket: Kirish. Google bilan kirish -> /rol (2-qadam, Supabase OAuth).
class KirishScreen extends StatelessWidget {
  const KirishScreen({super.key});

  Future<void> _signInWithGoogle(BuildContext context) async {
    // Google OAuth: 2-qadamda sozlanadi (Supabase Auth -> Google provider,
    // redirect URL: ustatop://login-callback).
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'ustatop://login-callback',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Text('Xush kelibsiz', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text(
                'Ustalar va ish beruvchilarni bir joyda toping. Kirish uchun Gmail akkauntingizdan foydalaning.',
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => _signInWithGoogle(context),
                  icon: const Icon(Icons.g_mobiledata, size: 28),
                  label: const Text('Google bilan kirish'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Davom etish orqali siz Foydalanish shartlari va Maxfiylik siyosatiga rozilik bildirasiz.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
