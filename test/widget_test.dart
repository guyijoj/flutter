import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/main.dart';
import 'package:restaurant_app/pages/restaurant_page.dart';

void main() {
  Future<void> openApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const RestaurantApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'test123@mail.ru');
    await tester.enterText(find.byType(TextFormField).at(1), 'Test_123');
    await tester.ensureVisible(find.text('Войти'));
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
  }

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

  testWidgets('Каждая карточка показывает название блюда в SnackBar', (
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
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(dish.title),
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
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
}
