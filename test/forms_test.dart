import 'package:drift/native.dart';
import 'package:restaurant_app/data/app_database.dart';
import 'package:restaurant_app/di/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/main.dart';
import 'package:restaurant_app/models/user_account.dart';
import 'package:restaurant_app/widgets/text_field.dart';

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
  testWidgets('Выход из меню и профиля очищает историю и поля входа', (
    tester,
  ) async {
    await tester.pumpWidget(const RestaurantApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    for (final fromProfile in [false, true]) {
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'test123@mail.ru',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Test_123');
      await tester.ensureVisible(find.text('Войти'));
      await tester.tap(find.text('Войти'));
      await tester.pumpAndSettle();
      if (fromProfile) {
        await tester.tap(find.widgetWithText(NavigationDestination, 'Профиль'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Выйти'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Добро пожаловать!\nВойдите в свой аккаунт\nИли создайте новый',
        ),
        findsOneWidget,
      );
      for (final field in tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      )) {
        expect(field.controller!.text, isEmpty);
      }
      final context = tester.element(find.byType(Form));
      expect(Navigator.of(context).canPop(), isFalse);
      expect(tester.takeException(), isNull);
    }
  });

  test('Валидация обязательных полей, имени, email и сложности пароля', () {
    for (final type in InputFieldType.values) {
      expect(CustomTextFormField.validate(type, null), isNotNull);
      expect(CustomTextFormField.validate(type, '   '), isNotNull);
    }
    expect(
      CustomTextFormField.validate(InputFieldType.name, 'Иван Ёлкин'),
      isNull,
    );
    expect(
      CustomTextFormField.validate(InputFieldType.name, 'Иван123'),
      isNotNull,
    );
    for (final email in [
      'test@mail',
      'a@@mail.ru',
      '.a@mail.ru',
      'a@-mail.ru',
    ]) {
      expect(
        CustomTextFormField.validate(InputFieldType.email, email),
        isNotNull,
      );
    }
    expect(
      CustomTextFormField.validate(InputFieldType.email, 'a.b@mail.ru'),
      isNull,
    );
    for (final password in [
      'Abc123',
      'abcdef_',
      '12345_',
      'A_12',
      'Abc_ 123',
    ]) {
      expect(
        CustomTextFormField.validate(InputFieldType.password, password),
        isNotNull,
      );
    }
    expect(
      CustomTextFormField.validate(InputFieldType.password, 'Test_123'),
      isNull,
    );
    expect(
      CustomTextFormField.validate(
        InputFieldType.confirmPassword,
        'Test_123',
        password: 'Test_124',
      ),
      isNotNull,
    );
  });

  test('Сохранение профиля меняет данные для входа', () {
    final account = UserAccount();
    account.save(
      fullName: ' Анна Иванова ',
      email: ' anna@mail.ru ',
      password: 'Anna+123',
    );
    expect(account.fullName, 'Анна Иванова');
    expect(account.authenticate('ANNA@mail.ru', 'Anna+123'), isTrue);
    expect(account.authenticate('test123@mail.ru', 'Test_123'), isFalse);
  });

  testWidgets('Регистрация, несовпадение паролей, сохранение профиля и меню', (
    tester,
  ) async {
    await tester.pumpWidget(const RestaurantApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Зарегистрируйтесь'));
    await tester.tap(find.text('Зарегистрируйтесь'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Анна Иванова');
    await tester.enterText(fields.at(1), 'anna@mail.ru');
    await tester.enterText(fields.at(2), 'Anna+123');
    await tester.enterText(fields.at(3), 'Other_123');
    await tester.ensureVisible(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.text('Пароли не совпадают'), findsOneWidget);
    await tester.enterText(fields.at(3), 'Anna+123');
    await tester.ensureVisible(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(
      find.text('Регистрация завершена. Войдите в аккаунт.'),
      findsOneWidget,
    );
    await tester.enterText(fields.at(0), 'anna@mail.ru');
    await tester.enterText(fields.at(1), 'Anna+123');
    await tester.ensureVisible(find.text('Войти'));
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Профиль'));
    await tester.pumpAndSettle();
    expect(find.text('Профиль'), findsWidgets);
    expect(find.text('Анна Иванова'), findsOneWidget);
    await tester.enterText(fields.at(0), 'Анна Петрова');
    await tester.enterText(fields.at(2), 'New_123');
    await tester.enterText(fields.at(3), 'New_123');
    await tester.ensureVisible(find.text('Сохранить'));
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Данные профиля сохранены'), findsOneWidget);
    expect(find.text('Анна Петрова'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Перейти в меню ресторана'));
    await tester.tap(find.text('Перейти в меню ресторана'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('restaurant-title')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ошибки входа, переключение фокуса и видимости пароля', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const RestaurantApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Войти'));
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Заполните поле'), findsNWidgets(2));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'wrong@mail.ru');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(1))
          .focusNode
          .hasFocus,
      isTrue,
    );
    await tester.enterText(fields.at(1), 'Wrong_123');
    await tester.ensureVisible(find.byTooltip('Показать пароль'));
    await tester.tap(find.byTooltip('Показать пароль'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isFalse,
    );
    await tester.ensureVisible(find.text('Войти'));
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Неверный email или пароль'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
