import '../../models/dish.dart';

sealed class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  HomeLoaded(List<Dish> dishes) : dishes = List.unmodifiable(dishes);

  final List<Dish> dishes;
}

class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;
}
