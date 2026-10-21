import 'package:flutter/material.dart';

import '../models/user_account.dart';
import 'profile_page.dart';

class Dish {
  final String title;
  final String image;
  final String description;

  const Dish(this.title, this.image, this.description);
}

const dishes = [
  Dish('Паста', 'pasta.jpg', 'Паста с овощами и ароматными травами.'),
  Dish('Пицца', 'pizza.jpg', 'Пицца с томатами и сыром.'),
  Dish('Салат', 'salad.jpg', 'Салат из свежих овощей и зелени.'),
  Dish('Стейк', 'steak.jpg', 'Мясо на гриле с гарниром.'),
  Dish('Тирамису', 'dessert.jpg', 'Итальянский десерт с кофе и какао.'),
];

class RestaurantPage extends StatelessWidget {
  const RestaurantPage({super.key, required this.account});

  final UserAccount account;

  // Уведомление с названием выбранного блюда.
  void _showDish(BuildContext context, Dish dish) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(dish.title), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ресторан Basilico'),
        actions: [
          IconButton(
            tooltip: 'Профиль',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfilePage(account: account),
              ),
            ),
          ),
        ],
        backgroundColor: Colors.green.shade100,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            // Вертикальный список: описание, галерея и карточки блюд.
            child: ListView(
              key: const ValueKey('menu-list'),
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Ресторан Basilico',
                  key: ValueKey('restaurant-title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Lora', fontSize: 28),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ресторан итальянской кухни. В нашем меню есть паста, '
                  'пицца, салаты, горячие блюда и десерты.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Горизонтальному ListView обязательно задаём высоту.
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    key: const ValueKey('gallery-list'),
                    scrollDirection: Axis.horizontal,
                    itemCount: dishes.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final dish = dishes[index];
                      // ClipRRect скругляет углы изображения.
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/${dish.image}',
                          key: ValueKey('gallery-image-$index'),
                          width: 240,
                          height: 180,
                          fit: BoxFit.cover,
                          semanticLabel: dish.title,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Меню',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                // Каждое блюдо — карточка с описанием и двумя иконками.
                ...dishes.map(
                  (dish) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      key: ValueKey('dish-${dish.image}'),
                      leading: const Icon(
                        Icons.restaurant_menu,
                        color: Colors.green,
                      ),
                      title: Text(dish.title),
                      subtitle: Text(dish.description),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showDish(context, dish),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const ListTile(
                  leading: Icon(Icons.person_outline),
                  // Замените подпись своими данными.
                  title: Text('Нгуен Тхе Винь'),
                  subtitle: Text('ИКБО-63-23'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
