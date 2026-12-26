import 'package:flutter/material.dart';

/// Maket: Rol tanlash. Karta bosilganda o'z profil sahifasiga o'tadi.
class RolTanlashScreen extends StatelessWidget {
  const RolTanlashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rol tanlash')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Siz kimsiz?', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Rolni bir marta tanlaysiz. Keyinchalik uni o\'zgartirib bo\'lmaydi.'),
            const SizedBox(height: 24),
            _RoleCard(
              title: 'Men ustaman',
              subtitle: 'Kasbim bo\'yicha ish topaman, portfolio yarataman',
              icon: Icons.build,
              onTap: () => _go(context, 'usta'),
            ),
            const SizedBox(height: 14),
            _RoleCard(
              title: 'Men ish beruvchiman',
              subtitle: 'Ish uchun usta topaman, e\'lon joylayman',
              icon: Icons.business_center,
              onTap: () => _go(context, 'ish_beruvchi'),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String rol) {
    // Profil to'ldirish ekrani 4-qadamda qo'shiladi (rol parametri bilan).
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tanlandi: $rol (profil ekrani keyingi qadamda)')),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
