# Практическая работа № 9

**Дисциплина:** Проектирование и разработка кроссплатформенных мобильных приложений  
**Тема:** Светлая и тёмная темы с использованием Cubit  
**Выполнил:** Нгуен Тхе Винь, ИКБО-63-23

## Цель работы

Освоить динамическую смену светлой и тёмной тем с помощью Cubit и настроить собственное оформление приложения.

## Реализация

`ThemeCubit` хранит текущее состояние `ThemeMode` и переключает его между `light` и `dark`. В начале работы приложения выбрана светлая тема. Cubit зарегистрирован в DI с помощью Injectable; сгенерированный `di.config.dart` регистрирует его как factory. В корне приложения `BlocProvider` получает Cubit из GetIt, а `BlocBuilder` передаёт состояние в `MaterialApp.themeMode`.

`AppTheme` задаёт светлую и тёмную темы: фон, AppBar, текст, карточки, иконки и стиль ElevatedButton и FilledButton. `ThemeToggleAction` размещён в AppBar экранов входа, регистрации, меню, профиля и деталей блюда. Выбранная тема действует на всех страницах во время работы приложения. После перезапуска используется светлая тема; сохранение выбора в хранилище не реализовано.

## Структура проекта

![Структура проекта в VS Code](screenshots/project.jpg)

## Экраны приложения

### Главная страница: светлая тема

![Светлая тема](screenshots/home-light.jpg)

### Главная страница: тёмная тема

![Тёмная тема](screenshots/home-dark.jpg)

### Страница блюда: светлая тема

![Блюдо в светлой теме](screenshots/detail-light.jpg)

### Страница блюда: тёмная тема

![Блюдо в тёмной теме](screenshots/detail-dark.jpg)

## Программный код

### lib/theme/theme_cubit.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  void toggleTheme() {
    emit(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }
}
```

### lib/theme/app_theme.dart

```dart
import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData light = _create(Brightness.light);
  static final ThemeData dark = _create(Brightness.dark);

  static ThemeData _create(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: brightness,
    );
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      minimumSize: const Size(180, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF121A13)
          : const Color(0xFFF6FAF3),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? const Color(0xFF203A25)
            : const Color(0xFFCFE8CF),
        foregroundColor: isDark ? Colors.white : const Color(0xFF172B1A),
      ),
      textTheme: ThemeData(brightness: brightness).textTheme
          .apply(bodyColor: colors.onSurface, displayColor: colors.onSurface),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF27362A) : Colors.white,
      ),
      iconTheme: IconThemeData(color: colors.primary),
      listTileTheme: ListTileThemeData(iconColor: colors.primary),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF203A25)
            : const Color(0xFFE7F3E7),
        indicatorColor: colors.secondaryContainer,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        errorMaxLines: 3,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
    );
  }
}
```

### lib/theme/theme_toggle_action.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme_cubit.dart';

class ThemeToggleAction extends StatelessWidget {
  const ThemeToggleAction({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    return IconButton(
      tooltip: isDark ? 'Светлая тема' : 'Тёмная тема',
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: context.read<ThemeCubit>().toggleTheme,
    );
  }
}
```

### lib/main.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme/app_theme.dart';
import 'theme/theme_cubit.dart';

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
    return BlocProvider(
      create: (_) => getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Ресторан Basilico',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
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
        ),
      ),
    );
  }
}
```

### lib/pages/home_page.dart

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/theme_toggle_action.dart';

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
            const ThemeToggleAction(),
            LogoutButton(account: widget.account),
            IconButton(
              tooltip: 'Профиль',
              icon: const Icon(Icons.person_outline),
              onPressed: () => Navigator.pushNamed(context, Routes.profile),
            ),
          ],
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
                            leading: const Icon(Icons.restaurant_menu),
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

### lib/pages/detail_page.dart

```dart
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

### lib/di/di.config.dart

```dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:restaurant_app/bloc/home/home_bloc.dart' as _i61;
import 'package:restaurant_app/data/app_database.dart' as _i1071;
import 'package:restaurant_app/data/dish_repository.dart' as _i766;
import 'package:restaurant_app/theme/theme_cubit.dart' as _i948;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.factory<_i948.ThemeCubit>(() => _i948.ThemeCubit());
    gh.lazySingleton<_i1071.AppDatabase>(() => _i1071.AppDatabase());
    gh.lazySingleton<_i766.DishRepository>(
      () => _i766.DishRepository(gh<_i1071.AppDatabase>()),
    );
    gh.factory<_i61.HomeBloc>(() => _i61.HomeBloc(gh<_i766.DishRepository>()));
    return this;
  }
}
```

## Проверка

Выполнены `dart analyze` и `flutter test`; все 15 тестов прошли. Проверено переключение темы и её сохранение при переходе между главной страницей и страницей блюда. Обе темы также проверены в браузере.

## Вывод

В приложении добавлены две собственные темы. Cubit управляет выбранной темой, а DI-контейнер предоставляет его в корне приложения. Это позволяет менять оформление разных экранов согласованно.
