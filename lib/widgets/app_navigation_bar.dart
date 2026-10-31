import 'package:flutter/material.dart';

import '../routes.dart';

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({super.key, this.selectedIndex = 0});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    backgroundColor: Colors.green.shade50,
    indicatorColor: Colors.green.shade200,
    onDestinationSelected: (index) {
      if (index == 0) {
        if (ModalRoute.of(context)?.settings.name != Routes.home) {
          Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
        }
      } else if (selectedIndex != 1) {
        Navigator.pushNamed(context, Routes.profile);
      }
    },
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Главная',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Профиль',
      ),
    ],
  );
}
