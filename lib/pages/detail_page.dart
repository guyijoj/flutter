import 'package:flutter/material.dart';

import '../theme/theme_toggle_action.dart';

import '../widgets/app_navigation_bar.dart';
import 'home_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.dish});

  final Dish dish;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(dish.title),
      centerTitle: true,
      actions: const [ThemeToggleAction()],
    ),
    bottomNavigationBar: const AppNavigationBar(),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/${dish.image}',
                  height: 240,
                  fit: BoxFit.cover,
                  semanticLabel: dish.title,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                dish.title,
                style: const TextStyle(fontFamily: 'Lora', fontSize: 28),
              ),
              const SizedBox(height: 16),
              Text(dish.description, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 16),
              Text(
                dish.details,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
