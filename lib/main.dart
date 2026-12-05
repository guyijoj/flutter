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
