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
