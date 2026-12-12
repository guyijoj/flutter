// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:restaurant_app/bloc/home/home_bloc.dart' as _i61;
import 'package:restaurant_app/data/app_database.dart' as _i1071;
import 'package:restaurant_app/data/dish_repository.dart' as _i766;
import 'package:restaurant_app/theme/theme_cubit.dart' as _i948;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.factory<_i948.ThemeCubit>(() => _i948.ThemeCubit());
    gh.lazySingleton<_i1071.AppDatabase>(() => _i1071.AppDatabase());
    gh.lazySingleton<_i766.DishRepository>(
      () => _i766.DishRepository(gh<_i1071.AppDatabase>()),
    );
    gh.factory<_i61.HomeBloc>(() => _i61.HomeBloc(gh<_i766.DishRepository>()));
    return this;
  }
}
