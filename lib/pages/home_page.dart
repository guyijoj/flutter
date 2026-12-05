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
