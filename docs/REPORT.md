# Практическая работа №3

**Тема:** Виджеты. StatefulWidget.  
**Вариант:** веб-приложение для ресторана.

## Цель работы

Научиться подключать изображения и кастомный шрифт в Flutter, использовать StatefulWidget и setState для изменения интерфейса.

## Ход работы

Создана простая страница ресторана Basilico. На странице находятся заголовок, описание ресторана, фотография блюда, название, описание блюда, счётчик и кнопка «Следующее блюдо».

В папку assets/images добавлены пять изображений: pasta.jpg, pizza.jpg, salad.jpg, steak.jpg, dessert.jpg. В папку assets/fonts добавлен шрифт Lora.ttf и файл его лицензии OFL.txt. Ресурсы зарегистрированы в pubspec.yaml:

```yaml
name: restaurant_app
description: 'Веб-приложение ресторана Basilico. Практическая работа №3.'
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.13.2

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
  fonts:
    - family: Lora
      fonts:
        - asset: assets/fonts/Lora.ttf
```

Для вывода изображения используется Image.asset, а для заголовка — TextStyle с fontFamily: 'Lora'.

RestaurantPage — StatefulWidget. Его состояние содержит индекс _currentIndex. Кнопка и нажатие на фотографию вызывают метод _nextDish. В setState индекс увеличивается на единицу и берётся остаток от деления на количество изображений. Поэтому после пятого блюда снова показывается первое. Вместе с изображением обновляются название, описание и счётчик.

## Скриншоты

Начальное состояние:

![Первое блюдо](screenshots/simple-01.png)

После активации кнопки «Следующее блюдо»:

![Второе блюдо](screenshots/simple-02.png)

## Программный код

Полный листинг lib/main.dart:

```dart
import 'package:flutter/material.dart';

void main() => runApp(const RestaurantApp());

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ресторан Basilico',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const RestaurantPage(),
    );
  }
}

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

class RestaurantPage extends StatefulWidget {
  const RestaurantPage({super.key});

  @override
  State<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends State<RestaurantPage> {
  int _currentIndex = 0;

  // После последней картинки снова показываем первую.
  void _nextDish() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % dishes.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dish = dishes[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Практическая работа №3'),
        backgroundColor: Colors.green.shade100,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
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
                // Картинка и кнопка вызывают один обработчик.
                InkWell(
                  key: const ValueKey('gallery-image'),
                  onTap: _nextDish,
                  child: Image.asset(
                    'assets/images/${dish.image}',
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    semanticLabel: '${dish.title}. Нажмите для смены блюда',
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  dish.title,
                  key: const ValueKey('dish-title'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(dish.description, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text('${_currentIndex + 1} / ${dishes.length}'),
                const SizedBox(height: 12),
                ElevatedButton(
                  key: const ValueKey('next-dish'),
                  onPressed: _nextDish,
                  child: const Text('Следующее блюдо'),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Для смены блюда можно также нажать на фото.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

## Проверка и вывод

Анализ Dart завершён без замечаний, все три widget-теста пройдены, веб-сборка создана. Тесты проверяют циклическое переключение кнопкой и нажатием на фото, соответствие изображения текущему блюду, шрифт заголовка и отсутствие переполнений на экране шириной 375 px.

В результате подключены локальные ресурсы и реализовано изменение состояния интерфейса с помощью StatefulWidget и setState. Команды запуска находятся в README.md. Старые скриншоты с именами 01-desktop и аналогичными относятся к предыдущему оформлению; актуальные скриншоты имеют префикс simple-.
