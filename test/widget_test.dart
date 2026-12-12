import 'package:drift/native.dart';
import 'package:restaurant_app/data/app_database.dart';
import 'package:restaurant_app/di/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/main.dart';
import 'package:restaurant_app/pages/home_page.dart';
import 'package:restaurant_app/pages/detail_page.dart';
import 'package:restaurant_app/pages/loading_page.dart';

void main() {
  setUpAll(() {
    setupDI();
    getIt.unregister<AppDatabase>();
    getIt.registerSingleton<AppDatabase>(
      AppDatabase.forTesting(NativeDatabase.memory()),
    );
  });
  tearDownAll(() async {
    await getIt<AppDatabase>().close();
    await getIt.reset();
  });
  Future<void> openApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const RestaurantApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'test123@mail.ru');
    await tester.enterText(find.byType(TextFormField).at(1), 'Test_123');
    await tester.ensureVisible(find.text('Войти'));
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
  }

  testWidgets('Тема меняется и сохраняется при переходе к блюду', (
    tester,
  ) async {
    await openApp(tester, const Size(375, 812));
    expect(
      Theme.of(tester.element(find.byType(HomePage))).brightness,
      Brightness.light,
    );
    await tester.tap(find.byTooltip('Тёмная тема'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(HomePage))).brightness,
      Brightness.dark,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('dish-pasta.jpg')));
    await tester.tap(find.byKey(const ValueKey('dish-pasta.jpg')));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(DetailPage))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.byTooltip('Светлая тема'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(DetailPage))).brightness,
      Brightness.light,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(HomePage))).brightness,
      Brightness.light,
    );
  });

  testWidgets('Галерея прокручивается до последнего изображения', (
    tester,
  ) async {
    await openApp(tester, const Size(375, 812));
    final gallery = find.byKey(const ValueKey('gallery-list'));
    final firstImage = tester.widget<Image>(
      find.byKey(const ValueKey('gallery-image-0')),
    );
    expect(
      (firstImage.image as AssetImage).assetName,
      'assets/images/pasta.jpg',
    );
    for (var i = 0; i < 4; i++) {
      await tester.drag(gallery, const Offset(-250, 0));
      await tester.pumpAndSettle();
    }
    expect(
      find.byKey(const ValueKey('gallery-image-4')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Каждая карточка открывает своё блюдо, возврат сохраняет меню', (
    tester,
  ) async {
    await openApp(tester, const Size(375, 812));
    final menu = find.byKey(const ValueKey('menu-list'));
    final scrollable = find
        .descendant(of: menu, matching: find.byType(Scrollable))
        .first;
    for (final dish in dishes) {
      final card = find.byKey(ValueKey('dish-${dish.image}'));
      await tester.scrollUntilVisible(card, 100, scrollable: scrollable);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(
        tester.widget<DetailPage>(find.byType(DetailPage)).dish.title,
        dish.title,
      );
      expect(
        tester.widget<DetailPage>(find.byType(DetailPage)).dish.image,
        dish.image,
      );
      expect(find.text(dish.details), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('На низком экране можно прокрутить страницу без переполнений', (
    tester,
  ) async {
    await openApp(tester, const Size(568, 320));
    final title = tester.widget<Text>(
      find.byKey(const ValueKey('restaurant-title')),
    );
    expect(title.style?.fontFamily, 'Lora');
    final menu = find.byKey(const ValueKey('menu-list'));
    final scrollable = find
        .descendant(of: menu, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.text('ИКБО-63-23'),
      150,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    final footer = tester.getRect(find.text('ИКБО-63-23'));
    expect(footer.top, greaterThanOrEqualTo(56));
    expect(footer.bottom, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Заставка заменяется входом ровно через четыре секунды', (
    tester,
  ) async {
    await tester.pumpWidget(const RestaurantApp());
    expect(find.byType(LoadingPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 3999));
    expect(find.byType(LoadingPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(LoadingPage), findsNothing);
    expect(Navigator.of(tester.element(find.byType(Form))).canPop(), isFalse);
  });

  testWidgets('Сетка меняет число колонок на границе 600 пикселей', (
    tester,
  ) async {
    await openApp(tester, const Size(600, 900));
    int columns() =>
        (tester
                    .widget<GridView>(find.byKey(const ValueKey('dish-grid')))
                    .gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount;
    expect(columns(), 1);
    tester.view.physicalSize = const Size(601, 900);
    await tester.pumpAndSettle();
    expect(columns(), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Нижняя навигация доступна в меню, деталях и профиле', (
    tester,
  ) async {
    await openApp(tester, const Size(375, 812));
    await tester.ensureVisible(find.byKey(const ValueKey('dish-pasta.jpg')));
    await tester.tap(find.byKey(const ValueKey('dish-pasta.jpg')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Профиль'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Главная'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.byType(HomePage))).canPop(),
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}
