import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/bloc/home/home_bloc.dart';
import 'package:restaurant_app/bloc/home/home_event.dart';
import 'package:restaurant_app/bloc/home/home_state.dart';
import 'package:restaurant_app/data/dishes.dart';

void main() {
  test('BLoC загружает локальный список блюд', () async {
    final bloc = HomeBloc();
    addTearDown(bloc.close);
    expect(bloc.state, isA<HomeInitial>());
    final states = <HomeState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    bloc.add(const LoadDishes());
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect(states.map((state) => state.runtimeType), [HomeLoading, HomeLoaded]);
    expect((bloc.state as HomeLoaded).dishes, dishes);
  });
}
