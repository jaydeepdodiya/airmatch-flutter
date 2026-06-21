import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    try {
      final data = await _healthDataSource.checkHealth();
      emit(
        state.copyWith(
          apiStatus: ApiStatus.connected,
          apiService: data['service'] as String? ?? 'airmatch-api',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
