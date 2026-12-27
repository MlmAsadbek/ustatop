import 'package:flutter/material.dart';

import 'bosh_sahifa.dart';
import 'yon_menyu.dart';

/// Maket: Bosh sahifa. Pastki navigatsiya: Asosiy, Ishlar, Profil, Xabar, Bildirish.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tab = 0;

  static const _titles = ['Asosiy', 'Ishlar', 'Profil', 'Xabar', 'Bildirish'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _tab == 0 ? null : AppBar(title: Text(_titles[_tab])),
      body: _tab == 0 ? const BoshSahifa() : Center(child: Text(_titles[_tab])), // qolgan tablar keyingi qadamlarda
      drawer: const YonMenyu(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Asosiy'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Ishlar'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Xabar'),
          NavigationDestination(icon: Icon(Icons.notifications_none), label: 'Bildirish'),
        ],
      ),
    );
  }
}
