import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/bloc/home/home_bloc.dart';
import 'package:restaurant_app/bloc/home/home_event.dart';
import 'package:restaurant_app/bloc/home/home_state.dart';
import 'package:restaurant_app/data/app_database.dart';
import 'package:restaurant_app/data/dish_repository.dart';

void main() {
  test('BLoC загружает блюда из базы данных', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final bloc = HomeBloc(DishRepository(database));
    addTearDown(() async {
      await bloc.close();
      await database.close();
    });
    expect(bloc.state, isA<HomeInitial>());
    final loaded = bloc.stream.firstWhere((state) => state is HomeLoaded);
    bloc.add(const LoadDishes());
    final state = await loaded as HomeLoaded;
    expect(state.dishes.length, 5);
    expect(state.dishes.first.title, 'Паста');
    expect(state.dishes.first.image, 'pasta.jpg');
  });

  test('Данные сохраняются при повторном открытии базы', () async {
    final directory = await Directory.systemTemp.createTemp(
      'restaurant_db_test_',
    );
    final file = File('${directory.path}/restaurant.sqlite');
    final first = AppDatabase.forTesting(NativeDatabase(file));
    final rows = await first.select(first.dishes).get();
    await (first.delete(
      first.dishes,
    )..where((row) => row.id.equals(rows.first.id))).go();
    await first.close();

    final reopened = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(reopened.close);
    expect((await DishRepository(reopened).fetchDishes()).length, 4);
  });

  test('Начальное заполнение не повторяется при чтении базы', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DishRepository(database);
    expect((await repository.fetchDishes()).length, 5);
    expect((await repository.fetchDishes()).length, 5);
  });
}
