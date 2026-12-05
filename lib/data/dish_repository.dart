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
