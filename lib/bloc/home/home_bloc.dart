import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/dish_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this.repository) : super(const HomeInitial()) {
    on<LoadDishes>((event, emit) async {
      emit(const HomeLoading());
      try {
        final dishes = await repository.fetchDishes();
        emit(HomeLoaded(dishes));
      } catch (_) {
        emit(const HomeError('Не удалось загрузить меню'));
      }
    });
  }

  final DishRepository repository;
}
