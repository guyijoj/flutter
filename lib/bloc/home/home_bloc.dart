import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/dishes.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(const HomeInitial()) {
    on<LoadDishes>((event, emit) async {
      emit(const HomeLoading());
      try {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        emit(HomeLoaded(dishes));
      } catch (_) {
        emit(const HomeError('Не удалось загрузить меню'));
      }
    });
  }
}
