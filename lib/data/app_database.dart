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
