import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/error/result_guard.dart';
import '../../data/datasources/health_remote_datasource.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._healthDataSource) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshRequested>(_onRefresh);
  }

  final HealthRemoteDataSource _healthDataSource;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    await _checkHealth(emit);
  }

  Future<void> _onRefresh(
    HomeRefreshRequested event,
    Emitter<HomeState> emit,
  ) async {
    await _checkHealth(emit);
  }

  Future<void> _checkHealth(Emitter<HomeState> emit) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading, errorMessage: null));

    final result = await runGuarded(() async {
      final data = await _healthDataSource.checkHealth();
      return data['service'] as String? ?? 'airmatch-api';
    });

    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            apiStatus: ApiStatus.connected,
            apiService: value,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            apiStatus: ApiStatus.error,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }
}
