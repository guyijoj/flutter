# Практическая работа № 8

**Дисциплина:** Проектирование и разработка кроссплатформенных мобильных приложений  
**Выполнил:** Нгуен Тхе Винь, ИКБО-63-23

## Цель работы

Освоить реализацию слоя данных Flutter-приложения с локальной базой Drift, репозиторием и контейнером внедрения зависимостей GetIt + Injectable.

## Архитектура

Главная страница получает HomeBloc из контейнера GetIt. Блок запрашивает блюда у DishRepository. Репозиторий обращается к AppDatabase и преобразует строки таблицы в объекты Dish для интерфейса. При открытии блюда объект передаётся на DetailPage.

```text
HomePage → HomeBloc → DishRepository → AppDatabase → SQLite
```

### Таблица и миграции

Таблица Dishes содержит `id` (целое число с автоматическим увеличением), `title` (название), `description` (краткое описание) и `image` (имя файла изображения). Изображения находятся в assets/images, в базе хранится имя файла; путь строится при отображении. Подробный текст блюда определяется моделью по имени изображения.

Версия схемы — 1. При первом создании базы `onCreate` создаёт таблицу и заполняет её пятью блюдами из исходного списка. При последующих открытиях существующей базы начальное заполнение не повторяется. Переходов между версиями схемы пока нет: при будущих изменениях структуры потребуется увеличить версию и описать миграцию.

### Репозиторий и внедрение зависимостей

DishRepository выполняет чтение всех блюд и преобразует строки Drift в модель Dish. HomeBloc не обращается к таблице напрямую. Автоматически сгенерированный Injectable код регистрирует базу и репозиторий как lazy singleton, а HomeBloc как factory. Регистрация запускается в main через setupDI; HomePage получает блок через `getIt<HomeBloc>()`. Объекты базы, репозитория и блока не создаются вручную в UI.

Для браузера в проект добавлены соответствующие версии `sqlite3.wasm` и `drift_worker.js`. В браузере Drift сохраняет данные средствами доступного браузерного хранилища.

## Скриншоты

Необходимо добавить актуальные скриншоты структуры проекта и экранов HomePage и DetailPage после запуска приложения с базой данных.

## Программный код

Основные файлы: `lib/data/app_database.dart`, `lib/data/dish_repository.dart`, `lib/di/di.dart`, `lib/bloc/home/home_bloc.dart`, `lib/pages/home_page.dart` и `lib/main.dart`. Сгенерированные файлы Drift и Injectable находятся рядом с соответствующими исходными файлами.

### lib/bloc/home/home_bloc.dart

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/dish_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this.repository) : super(const HomeInitial()) {
    on<LoadDishes>((event, emit) async {
      emit(const HomeLoading());
      try {
        final dishes = await repository.fetchDishes();
        emit(HomeLoaded(dishes));
      } catch (_) {
        emit(const HomeError('Не удалось загрузить меню'));
      }
    });
  }

  final DishRepository repository;
}
```

### lib/bloc/home/home_event.dart

```dart
sealed class HomeEvent {
  const HomeEvent();
}

class LoadDishes extends HomeEvent {
  const LoadDishes();
}
```

### lib/bloc/home/home_state.dart

```dart
import '../../models/dish.dart';

sealed class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  HomeLoaded(List<Dish> dishes) : dishes = List.unmodifiable(dishes);

  final List<Dish> dishes;
}

class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;
}
```

### lib/data/app_database.dart

```dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';

import 'dishes.dart' as initial;

part 'app_database.g.dart';

@DataClassName('DishRow')
class Dishes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get image => text()();
  TextColumn get description => text()();
}

@lazySingleton
@DriftDatabase(tables: [Dishes])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : super(
        driftDatabase(
          name: 'restaurant_database',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch((batch) {
        batch.insertAll(
          dishes,
          initial.dishes
              .map(
                (dish) => DishesCompanion.insert(
                  title: dish.title,
                  image: dish.image,
                  description: dish.description,
                ),
              )
              .toList(),
        );
      });
    },
  );
}
```

### lib/data/dish_repository.dart

```dart
import 'package:injectable/injectable.dart';

import '../models/dish.dart';
import 'app_database.dart';

@lazySingleton
class DishRepository {
  final AppDatabase database;

  DishRepository(this.database);

  Future<List<Dish>> fetchDishes() async {
    final rows = await database.select(database.dishes).get();
    return rows
        .map((row) => Dish(row.title, row.image, row.description))
        .toList();
  }
}
```

### lib/data/dishes.dart

```dart
import '../models/dish.dart';

const dishes = [
  Dish('Паста', 'pasta.jpg', 'Паста с овощами и ароматными травами.'),
  Dish('Пицца', 'pizza.jpg', 'Пицца с томатами и сыром.'),
  Dish('Салат', 'salad.jpg', 'Салат из свежих овощей и зелени.'),
  Dish('Стейк', 'steak.jpg', 'Мясо на гриле с гарниром.'),
  Dish('Тирамису', 'dessert.jpg', 'Итальянский десерт с кофе и какао.'),
];
```

### lib/di/di.dart

```dart
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'di.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
void setupDI() => getIt.init();
```

### lib/main.dart

```dart
import 'package:flutter/material.dart';

import 'di/di.dart';
import 'models/user_account.dart';
import 'pages/login_page.dart';
import 'pages/loading_page.dart';
import 'pages/register_page.dart';
import 'pages/profile_page.dart';
import 'pages/home_page.dart';
import 'pages/detail_page.dart';
import 'routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupDI();
  runApp(const RestaurantApp());
}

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

### lib/models/dish.dart

```dart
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
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/user_account.dart';
import '../di/di.dart';
import '../models/dish.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/home/home_event.dart';
import '../bloc/home/home_state.dart';

export '../models/dish.dart';
export '../data/dishes.dart';
import '../widgets/logout_button.dart';
import '../routes.dart';
import '../widgets/app_navigation_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.account});

  final UserAccount account;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeBloc>()..add(const LoadDishes()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ресторан Basilico'),
          actions: [
            LogoutButton(account: widget.account),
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
        body: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is HomeInitial || state is HomeLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is HomeError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    TextButton(
                      onPressed: () =>
                          context.read<HomeBloc>().add(const LoadDishes()),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            }
            final dishes = (state as HomeLoaded).dishes;
            return _buildMenu(dishes);
          },
        ),
      ),
    );
  }

  Widget _buildMenu(List<Dish> dishes) {
    return LayoutBuilder(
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
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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

### pubspec.yaml

```yaml
name: restaurant_app
description: 'Веб-приложение ресторана Basilico. Практическая работа №6.'
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.13.2

dependencies:
  drift: ^2.35.0
  drift_flutter: ^0.3.1
  flutter:
    sdk: flutter
  flutter_bloc: ^9.1.1
  get_it: ^9.3.0
  injectable: ^3.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  drift_dev: ^2.35.0
  build_runner: ^2.16.1
  injectable_generator: ^3.1.3

flutter:
  uses-material-design: true
  assets:
    - assets/images/
  fonts:
    - family: Lora
      fonts:
        - asset: assets/fonts/Lora.ttf
```

## Вывод

Drift позволяет хранить данные локально в SQLite и работать с таблицами через Dart. Репозиторий отделяет получение данных от блока. DI-контейнер централизует создание зависимостей и передаёт их нужным компонентам.
