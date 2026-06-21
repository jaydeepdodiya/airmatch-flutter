import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../auth/auth_token_provider.dart';
import '../auth/firebase_auth_token_provider.dart';
import '../network/dio_client.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up_with_email.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/home/data/datasources/health_remote_datasource.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/trips/data/datasources/trip_remote_datasource.dart';
import '../../features/trips/data/repositories/trip_repository_impl.dart';
import '../../features/trips/domain/repositories/trip_repository.dart';
import '../../features/trips/domain/usecases/create_trip.dart';
import '../../features/trips/domain/usecases/get_matches.dart';
import '../../features/trips/domain/usecases/get_trips.dart';
import '../../features/trips/presentation/bloc/trip_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies({required bool firebaseReady}) async {
  if (firebaseReady) {
    sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
    sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());
    sl.registerLazySingleton<AuthTokenProvider>(
      () => FirebaseAuthTokenProvider(sl()),
    );
  } else {
    sl.registerLazySingleton<AuthTokenProvider>(_NoAuthTokenProvider.new);
  }

  sl.registerLazySingleton(() => DioClient(sl()));

  final authRepository = firebaseReady
      ? AuthRepositoryImpl(
          AuthRemoteDataSourceImpl(
            firebaseAuth: sl<FirebaseAuth>(),
            googleSignIn: sl<GoogleSignIn>(),
            dioClient: sl(),
          ),
        )
      : _StubAuthRepository();

  if (firebaseReady) {
    sl.registerLazySingleton<AuthRepository>(() => authRepository);
  }

  sl.registerLazySingleton(() => SignInWithGoogle(authRepository));
  sl.registerLazySingleton(() => SignInWithEmail(authRepository));
  sl.registerLazySingleton(() => SignUpWithEmail(authRepository));
  sl.registerLazySingleton(() => SignOut(authRepository));

  sl.registerFactory(
    () => AuthBloc(
      repository: authRepository,
      signInWithGoogle: sl(),
      signInWithEmail: sl(),
      signUpWithEmail: sl(),
      signOut: sl(),
      firebaseReady: firebaseReady,
    ),
  );

  sl.registerLazySingleton<HealthRemoteDataSource>(
    () => HealthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TripRemoteDataSource>(
    () => TripRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TripRepository>(
    () => TripRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetTrips(sl()));
  sl.registerLazySingleton(() => CreateTrip(sl()));
  sl.registerLazySingleton(() => GetMatches(sl()));
  sl.registerFactory(() => HomeBloc(sl()));
  sl.registerFactory(
    () => TripBloc(
      getTrips: sl(),
      createTrip: sl(),
      getMatches: sl(),
    ),
  );
}

class _NoAuthTokenProvider implements AuthTokenProvider {
  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => null;
}

class _StubAuthRepository implements AuthRepository {
  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();

  @override
  AuthUser? get currentUser => null;

  @override
  Future<AuthUser> signInWithGoogle() =>
      throw UnimplementedError('Configure Firebase first');

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError('Configure Firebase first');

  @override
  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) =>
      throw UnimplementedError('Configure Firebase first');

  @override
  Future<void> signOut() async {}

  @override
  Future<void> syncProfileToBackend() async {}
}
