# Практическая работа №6

**Дисциплина:** Проектирование и разработка кроссплатформенных мобильных приложений.  
**Тема:** Навигация и маршрутизация в приложении. Адаптивный дизайн приложения.  
**Приложение:** Ресторан Basilico.  
**Выполнил:** Нгуен Тхе Винь, ИКБО-63-23.

## Цель работы

Освоить навигацию между экранами Flutter, именованные маршруты Navigator API,
нижнюю панель NavigationBar и адаптацию интерфейса к размеру окна и платформе.

## Выполнение задания

1. Добавлен экран `loading_page.dart`: иконка, название ресторана, автоматический
   переход к авторизации через 4 секунды с заменой маршрута. Таймер отменяется в dispose.
2. Главный экран вынесен в `home_page.dart`. Сохранены описание ресторана,
   горизонтальная галерея, карточки блюд и сведения о студенте.
3. Экран `detail_page.dart` принимает выбранный объект Dish через аргументы маршрута,
   показывает фотографию и описание. Стрелка «Назад» возвращает к меню.
4. Имена маршрутов вынесены в `routes.dart`, таблица и построитель маршрутов
   определены в `main.dart`. Использован императивный подход Navigator 1.0,
   разрешённый методичкой; сторонние библиотеки не требуются.
5. Добавлена NavigationBar с пунктами «Главная» и «Профиль». Панель видна
   на главной, в детализации и профиле. Возврат из профиля сохраняет предыдущий экран;
   выбор «Главная» открывает меню и очищает лишние маршруты.
6. LayoutBuilder определяет ширину области: до 600 пикселей включительно
   GridView выводит одну колонку, при ширине более 600 — две.
   На веб и настольных платформах вертикальные интервалы увеличены до 32 пикселей,
   на мобильных составляют 20 пикселей. Содержимое прокручивается на низких экранах.

## Схема переходов

- Заставка → через 4 секунды → авторизация (pushReplacementNamed).
- Авторизация → регистрация (pushNamed); «Назад» и «Войдите» → авторизация (pop).
- Успешная регистрация → авторизация (pop), сообщение о завершении регистрации.
- Успешная авторизация → главная (pushReplacementNamed).
- Карточка блюда → детали (pushNamed с Dish); «Назад» → главная (pop).
- NavigationBar «Профиль» → профиль (pushNamed).
- NavigationBar «Главная» → главная (pushNamedAndRemoveUntil).
- Выход из аккаунта → авторизация с очисткой истории и полей.

## Проверка

Пройдено 11 автоматических тестов: валидация, регистрация, сохранение профиля,
ошибочный вход, фокус и видимость пароля, выход, галерея, все карточки блюд,
прокрутка низкого экрана, время заставки, граница 600/601 пиксель и нижняя навигация.
`dart analyze lib test` — замечаний нет. `flutter build web --no-web-resources-cdn`
— веб-приложение собрано. Дополнительно выполнена проверка интерфейса в Chrome.

Тестовый вход: `test123@mail.ru`, пароль `Test_123`.
Учётная запись хранится в памяти до перезапуска приложения, как в предыдущей работе.

## Структура файлов и результаты

### Заставка с иконкой и названием

![Заставка с иконкой и названием](screenshots/01-loading.png)

### Авторизация

![Авторизация](screenshots/02-login.png)

### Регистрация с возвратом к авторизации

![Регистрация с возвратом к авторизации](screenshots/03-register.png)

### Главная: одна колонка, окно 390 × 844

![Главная: одна колонка, окно 390 × 844](screenshots/04-home-mobile.png)

### Главная: две колонки, окно 1280 × 1000

![Главная: две колонки, окно 1280 × 1000](screenshots/05-home-desktop.png)

### Детализация выбранного блюда

![Детализация выбранного блюда](screenshots/06-detail.png)

### Профиль и нижняя навигация

![Профиль и нижняя навигация](screenshots/07-profile.png)

### Структура проекта в панели Project Android Studio

![Структура проекта в панели Project Android Studio](screenshots/08-project.png)

## Программный код приложения

### pubspec.yaml

```yaml
name: restaurant_app
description: 'Веб-приложение ресторана Basilico. Практическая работа №6.'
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

### lib/main.dart

```dart
import 'package:flutter/material.dart';

import 'models/user_account.dart';
import 'pages/login_page.dart';
import 'pages/loading_page.dart';
import 'pages/register_page.dart';
import 'pages/profile_page.dart';
import 'pages/home_page.dart';
import 'pages/detail_page.dart';
import 'routes.dart';

void main() => runApp(const RestaurantApp());

class RestaurantApp extends StatefulWidget {
  const RestaurantApp({super.key});

  @override
  State<RestaurantApp> createState() => _RestaurantAppState();
}

class _RestaurantAppState extends State<RestaurantApp> {
  final _account = UserAccount();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ресторан Basilico',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          errorMaxLines: 3,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            minimumSize: const Size(180, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: Routes.loading,
      routes: {
        Routes.loading: (_) => const LoadingPage(),
        Routes.login: (_) => LoginPage(account: _account),
        Routes.register: (_) => RegisterPage(account: _account),
        Routes.home: (_) => HomePage(account: _account),
        Routes.profile: (_) => ProfilePage(account: _account),
      },
      onGenerateRoute: (settings) {
        if (settings.name == Routes.detail && settings.arguments is Dish) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => DetailPage(dish: settings.arguments! as Dish),
          );
        }
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: Routes.home),
          builder: (_) => HomePage(account: _account),
        );
      },
    );
  }
}
```

### lib/models/user_account.dart

```dart
// Учебная модель: данные живут только до перезапуска приложения.
// В реальном приложении проверку пароля выполняет сервер.
class UserAccount {
  String fullName = 'Нгуен Тхе Винь';
  String email = 'test123@mail.ru';
  String _password = 'Test_123';
  String avatar = 'assets/images/pasta.jpg';

  bool authenticate(String email, String password) =>
      this.email.toLowerCase() == email.trim().toLowerCase() &&
      _password == password;

  void save({
    required String fullName,
    required String email,
    required String password,
  }) {
    this.fullName = fullName.trim();
    this.email = email.trim();
    _password = password;
  }
}
```

### lib/pages/detail_page.dart

```dart
import 'package:flutter/material.dart';

import '../widgets/app_navigation_bar.dart';
import 'home_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.dish});

  final Dish dish;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(dish.title), centerTitle: true),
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
```

### lib/pages/home_page.dart

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../widgets/logout_button.dart';
import '../routes.dart';
import '../widgets/app_navigation_bar.dart';

class Dish {
  final String title;
  final String image;
  final String description;

  String get details => switch (image) {
    'pasta.jpg' => 'Пасту подаём с сезонными овощами, оливковым маслом и свежими травами. Это лёгкое основное блюдо в традициях итальянской кухни.',
    'pizza.jpg' => 'Тонкое тесто, томатный соус и расплавленный сыр. Пицца выпекается до румяной корочки и подаётся горячей.',
    'salad.jpg' => 'Свежие овощи и зелень с лёгкой заправкой на основе оливкового масла. Подойдёт как самостоятельное блюдо или дополнение к горячему.',
    'steak.jpg' => 'Стейк готовится на гриле и подаётся с гарниром. Желаемую степень прожарки можно уточнить у официанта.',
    _ => 'Нежный итальянский десерт со сливочным кремом, кофейной пропиткой и какао. Хорошо сочетается с чашкой эспрессо.',
  };

  const Dish(this.title, this.image, this.description);
}

const dishes = [
  Dish('Паста', 'pasta.jpg', 'Паста с овощами и ароматными травами.'),
  Dish('Пицца', 'pizza.jpg', 'Пицца с томатами и сыром.'),
  Dish('Салат', 'salad.jpg', 'Салат из свежих овощей и зелени.'),
  Dish('Стейк', 'steak.jpg', 'Мясо на гриле с гарниром.'),
  Dish('Тирамису', 'dessert.jpg', 'Итальянский десерт с кофе и какао.'),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.account});

  final UserAccount account;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ресторан Basilico'),
        actions: [
          LogoutButton(account: account),
          IconButton(
            tooltip: 'Профиль',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, Routes.profile),
          ),
        ],
        backgroundColor: Colors.green.shade100,
        centerTitle: true,
      ),
      bottomNavigationBar: const AppNavigationBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 600;
          final desktop =
              kIsWeb ||
              {
                TargetPlatform.macOS,
                TargetPlatform.windows,
                TargetPlatform.linux,
              }.contains(defaultTargetPlatform);
          final spacing = desktop ? 32.0 : 20.0;
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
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
                    SizedBox(height: spacing),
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
                    SizedBox(height: spacing),
                    const Text(
                      'Меню',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      key: const ValueKey('dish-grid'),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: wide ? 2 : 1,
                        mainAxisExtent: 112,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: dishes.length,
                      itemBuilder: (context, index) {
                        final dish = dishes[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: Center(
                            child: ListTile(
                              key: ValueKey('dish-${dish.image}'),
                              leading: const Icon(
                                Icons.restaurant_menu,
                                color: Colors.green,
                              ),
                              title: Text(dish.title),
                              subtitle: Text(dish.description),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.pushNamed(
                                context,
                                Routes.detail,
                                arguments: dish,
                              ),
                            ),
                          ),
                        );
                      },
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
          );
        },
      ),
    );
  }
}
```

### lib/pages/loading_page.dart

```dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../routes.dart';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), () {
      if (mounted) Navigator.pushReplacementNamed(context, Routes.login);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.green.shade50,
    body: const SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: Colors.white,
                child: Icon(Icons.restaurant, size: 48, color: Colors.green),
              ),
              SizedBox(height: 40),
              Text(
                'Basilico',
                style: TextStyle(fontFamily: 'Lora', fontSize: 36),
              ),
              SizedBox(height: 12),
              Text('Ресторан итальянской кухни'),
            ],
          ),
        ),
      ),
    ),
  );
}
```

### lib/pages/login_page.dart

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../widgets/form_layout.dart';
import '../widgets/text_field.dart';
import '../routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.account});
  final UserAccount account;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!widget.account.authenticate(_email.text, _password.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Неверный email или пароль')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Basilico')),
    body: FormLayout(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Добро пожаловать!\nВойдите в свой аккаунт\nИли создайте новый',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 32),
            CustomTextFormField(
              inputType: InputFieldType.email,
              labelText: 'Email',
              controller: _email,
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: 16),
            CustomTextFormField(
              inputType: InputFieldType.password,
              labelText: 'Пароль',
              controller: _password,
              focusNode: _passwordFocus,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Восстановление доступа'),
                    content: const Text(
                      'В учебной версии восстановление через почту недоступно. '
                      'Для проверки используйте test123@mail.ru и пароль Test_123 '
                      'или создайте новый аккаунт.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Понятно'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Забыли пароль?'),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Войти'),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'Тестовый вход: test123@mail.ru · Test_123',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Нет аккаунта?'),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.register),
                  child: const Text('Зарегистрируйтесь'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
```

### lib/pages/profile_page.dart

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../widgets/account_form.dart';
import '../widgets/form_layout.dart';
import '../widgets/logout_button.dart';
import '../routes.dart';
import '../widgets/app_navigation_bar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.account});
  final UserAccount account;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<void> _chooseAvatar() async {
    final avatar = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Выберите фото профиля'),
        children: [
          for (final image in ['pasta', 'pizza', 'salad', 'steak', 'dessert'])
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(context, 'assets/images/$image.jpg'),
              child: Image.asset(
                'assets/images/$image.jpg',
                height: 90,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
    if (avatar != null && mounted) {
      setState(() => widget.account.avatar = avatar);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Профиль'),
      centerTitle: true,
      actions: [LogoutButton(account: widget.account)],
    ),
    bottomNavigationBar: const AppNavigationBar(selectedIndex: 1),
    body: FormLayout(
      child: Column(
        children: [
          Semantics(
            label: 'Изменить фото профиля',
            button: true,
            child: InkWell(
              onTap: _chooseAvatar,
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      widget.account.avatar,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Icon(Icons.camera_alt, color: Colors.white, size: 40),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AccountForm(
            initialName: widget.account.fullName,
            initialEmail: widget.account.email,
            buttonText: 'Сохранить',
            onSave: (name, email, password) {
              widget.account.save(
                fullName: name,
                email: email,
                password: password,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Данные профиля сохранены')),
              );
            },
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.home,
              (_) => false,
            ),
            child: const Text('Перейти в меню ресторана'),
          ),
        ],
      ),
    ),
  );
}
```

### lib/pages/register_page.dart

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../widgets/account_form.dart';
import '../widgets/form_layout.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key, required this.account});
  final UserAccount account;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Регистрация'), centerTitle: true),
    body: FormLayout(
      child: Column(
        children: [
          AccountForm(
            buttonText: 'Зарегистрироваться',
            onSave: (name, email, password) {
              account.save(fullName: name, email: email, password: password);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Регистрация завершена. Войдите в аккаунт.'),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Уже есть аккаунт?'),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Войдите'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

### lib/pages/restaurant_page.dart

```dart
// Совместимость с названием главного экрана из предыдущей работы.
export 'home_page.dart' show Dish, dishes, HomePage;

import 'home_page.dart';

typedef RestaurantPage = HomePage;
```

### lib/routes.dart

```dart
class Routes {
  static const loading = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const detail = '/detail';
  static const profile = '/profile';
}
```

### lib/widgets/account_form.dart

```dart
import 'package:flutter/material.dart';

import 'text_field.dart';

class AccountForm extends StatefulWidget {
  const AccountForm({
    super.key,
    this.initialName = '',
    this.initialEmail = '',
    required this.buttonText,
    required this.onSave,
  });
  final String initialName;
  final String initialEmail;
  final String buttonText;
  final void Function(String name, String email, String password) onSave;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmationFocus = FocusNode();

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirmation]) {
      controller.dispose();
    }
    for (final focus in [_emailFocus, _passwordFocus, _confirmationFocus]) {
      focus.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final name = _name.text;
    final email = _email.text;
    widget.onSave(name, email, _password.text);
    _formKey.currentState?.reset();
    _name.text = name;
    _email.text = email;
    _password.clear();
    _confirmation.clear();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextFormField(
          inputType: InputFieldType.name,
          labelText: 'ФИО',
          controller: _name,
          onFieldSubmitted: (_) => _emailFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          inputType: InputFieldType.email,
          labelText: 'Email',
          controller: _email,
          focusNode: _emailFocus,
          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          inputType: InputFieldType.password,
          labelText: 'Пароль',
          hintText: 'Например, Basilico_123',
          controller: _password,
          focusNode: _passwordFocus,
          onFieldSubmitted: (_) => _confirmationFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          inputType: InputFieldType.confirmPassword,
          labelText: 'Повторите пароль',
          controller: _confirmation,
          passwordController: _password,
          focusNode: _confirmationFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 28),
        Center(
          child: FilledButton(
            onPressed: _submit,
            child: Text(widget.buttonText),
          ),
        ),
      ],
    ),
  );
}
```

### lib/widgets/app_navigation_bar.dart

```dart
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
```

### lib/widgets/form_layout.dart

```dart
import 'package:flutter/material.dart';

// Прокрутка сохраняет доступ к кнопкам на низком экране и с клавиатурой.
class FormLayout extends StatelessWidget {
  const FormLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: child,
        ),
      ),
    ),
  );
}
```

### lib/widgets/logout_button.dart

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../routes.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, required this.account});

  final UserAccount account;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Выйти',
    icon: const Icon(Icons.logout),
    onPressed: () {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
    },
  );
}
```

### lib/widgets/text_field.dart

```dart
import 'package:flutter/material.dart';

enum InputFieldType { name, email, password, confirmPassword }

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    required this.inputType,
    required this.labelText,
    required this.controller,
    this.hintText,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.passwordController,
  });

  final InputFieldType inputType;
  final String labelText;
  final String? hintText;
  final TextEditingController controller;
  final TextEditingController? passwordController;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  static String? validate(
    InputFieldType type,
    String? value, {
    String? password,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Заполните поле';
    }
    switch (type) {
      case InputFieldType.name:
        if (!RegExp(r'^[A-Za-zА-Яа-яЁё]+(?: +[A-Za-zА-Яа-яЁё]+)*$')
            .hasMatch(value.trim())) {
          return 'Имя может содержать только буквы и пробелы';
        }
      case InputFieldType.email:
        if (!RegExp(
          r'^[A-Za-z0-9!#$%&\x27*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&\x27*+/=?^_`{|}~-]+)*@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)+$',
        ).hasMatch(value.trim())) {
          return 'Введите корректный email, например name@mail.ru';
        }
      case InputFieldType.password:
        if (value.length < 6 ||
            !RegExp(r'[A-Za-zА-Яа-яЁё]').hasMatch(value) ||
            !RegExp(r'\d').hasMatch(value) ||
            !RegExp(r'[+_\-]').hasMatch(value) ||
            RegExp(r'\s').hasMatch(value)) {
          return 'Не менее 6 символов: буквы, цифры и +, _ или -; без пробелов';
        }
      case InputFieldType.confirmPassword:
        if (value != password) return 'Пароли не совпадают';
    }
    return null;
  }

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _hidePassword = true;

  @override
  Widget build(BuildContext context) {
    final isPassword =
        widget.inputType == InputFieldType.password ||
        widget.inputType == InputFieldType.confirmPassword;
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: isPassword && _hidePassword,
      autocorrect: !isPassword && widget.inputType == InputFieldType.name,
      enableSuggestions: !isPassword,
      keyboardType: widget.inputType == InputFieldType.email
          ? TextInputType.emailAddress
          : TextInputType.text,
      textCapitalization: widget.inputType == InputFieldType.name
          ? TextCapitalization.words
          : TextCapitalization.none,
      textInputAction: widget.textInputAction,
      onFieldSubmitted:
          widget.onFieldSubmitted ?? (_) => FocusScope.of(context).nextFocus(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        prefixIcon: Icon(switch (widget.inputType) {
          InputFieldType.name => Icons.person_outline,
          InputFieldType.email => Icons.email_outlined,
          _ => Icons.security,
        }),
        suffixIcon: isPassword
            ? IconButton(
                tooltip: _hidePassword ? 'Показать пароль' : 'Скрыть пароль',
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
      validator: (value) => CustomTextFormField.validate(
        widget.inputType,
        value,
        password: widget.passwordController?.text,
      ),
    );
  }
}
```

## Вывод

В приложение добавлены именованные маршруты, заставка и детализация блюд.
NavigationBar связывает главную и профиль, а адаптивная сетка меняет число колонок
при изменении ширины окна. Навигация и формы проверены автоматическими тестами.
