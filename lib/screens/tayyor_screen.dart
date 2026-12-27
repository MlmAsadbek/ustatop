import 'package:flutter/material.dart';

import 'main_screen.dart';

/// Maket: Tayyor. "Profil tayyor!" -> Bosh sahifa.
class TayyorScreen extends StatelessWidget {
  const TayyorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 120, color: Color(0xFF16A36A)),
              const SizedBox(height: 24),
              Text('Profil tayyor!', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text(
                'Endi ustalar va ish beruvchilar sizni topishi mumkin.',
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainScreen()),
                    (_) => false,
                  ),
                  child: const Text('Bosh sahifaga o\'tish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
