import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/features/home/data/datasources/health_remote_datasource.dart';
import 'package:airmatch/features/home/presentation/bloc/home_bloc.dart';

class _MockHealthDataSource extends Mock implements HealthRemoteDataSource {}

void main() {
  late _MockHealthDataSource dataSource;
  late HomeBloc bloc;

  setUp(() {
    dataSource = _MockHealthDataSource();
    bloc = HomeBloc(dataSource);
  });

  tearDown(() => bloc.close());

  blocTest<HomeBloc, HomeState>(
    'emits connected when health check succeeds',
    build: () {
      when(() => dataSource.checkHealth()).thenAnswer(
        (_) async => {'status': 'ok', 'service': 'airmatch-api'},
      );
      return bloc;
    },
    act: (bloc) => bloc.add(const HomeStarted()),
    expect: () => [
      const HomeState(apiStatus: ApiStatus.loading),
      const HomeState(
        apiStatus: ApiStatus.connected,
        apiService: 'airmatch-api',
      ),
    ],
  );
}
