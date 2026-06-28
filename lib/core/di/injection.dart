import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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
import '../../features/map/data/datasources/places_remote_datasource.dart';
import '../../features/map/data/repositories/places_repository_impl.dart';
import '../../features/map/domain/repositories/places_repository.dart';
import '../../features/map/presentation/cubit/destination_picker_cubit.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile.dart';
import '../../features/profile/domain/usecases/update_profile.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/matches/data/datasources/match_remote_datasource.dart';
import '../../features/matches/data/repositories/match_repository_impl.dart';
import '../../features/matches/domain/repositories/match_repository.dart';
import '../../features/matches/domain/usecases/get_match_requests.dart';
import '../../features/matches/domain/usecases/respond_to_match_request.dart';
import '../../features/matches/domain/usecases/send_match_request.dart';
import '../../features/matches/presentation/bloc/match_bloc.dart';
import '../../features/chat/data/datasources/chat_datasources.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/get_chat_session.dart';
import '../../features/chat/domain/usecases/send_chat_message.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/notifications/data/datasources/push_remote_datasource.dart';
import '../location/location_service.dart';
import '../push/push_notification_service.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies({required bool firebaseReady}) async {
  if (firebaseReady) {
    sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
    sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());
    sl.registerLazySingleton<FirebaseMessaging>(() => FirebaseMessaging.instance);
    sl.registerLazySingleton<AuthTokenProvider>(
      () => FirebaseAuthTokenProvider(sl()),
    );
    sl.registerLazySingleton(() => PushTokenRemoteDataSource(sl()));
    sl.registerLazySingleton(
      () => PushNotificationService(
        messaging: sl(),
        tokenRemote: sl(),
      ),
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
  sl.registerLazySingleton(ThemeCubit.new);
  sl.registerLazySingleton(LocationService.new);
  sl.registerLazySingleton(PlacesRemoteDataSource.new);
  sl.registerLazySingleton<PlacesRepository>(
    () => PlacesRepositoryImpl(sl()),
  );
  sl.registerFactory(
    () => DestinationPickerCubit(
      placesRepository: sl(),
      locationService: sl(),
    ),
  );
  sl.registerLazySingleton(() => ProfileRemoteDataSource(sl()));
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => UpdateProfile(sl()));
  sl.registerFactory(
    () => ProfileBloc(
      getProfile: sl(),
      updateProfile: sl(),
    ),
  );
  sl.registerLazySingleton(() => MatchRemoteDataSource(sl()));
  sl.registerLazySingleton<MatchRepository>(
    () => MatchRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetMatchRequests(sl()));
  sl.registerLazySingleton(() => SendMatchRequest(sl()));
  sl.registerLazySingleton(() => RespondToMatchRequest(sl()));
  sl.registerFactory(
    () => MatchBloc(
      getMatchRequests: sl(),
      sendMatchRequest: sl(),
      respondToMatchRequest: sl(),
    ),
  );
  sl.registerFactory(
    () => TripBloc(
      getTrips: sl(),
      createTrip: sl(),
      getMatches: sl(),
    ),
  );
  sl.registerLazySingleton(() => ChatRemoteDataSource(sl()));
  sl.registerLazySingleton(() => ChatNotifyRemoteDataSource(sl()));
  sl.registerLazySingleton(FirestoreChatDataSource.new);
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remote: sl(), firestore: sl(), notifyRemote: sl()),
  );
  sl.registerLazySingleton(() => GetChatSession(sl()));
  sl.registerLazySingleton(() => SendChatMessage(sl()));
  sl.registerFactory(
    () => ChatBloc(
      getChatSession: sl(),
      sendChatMessage: sl(),
      repository: sl(),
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

  @override
  Future<AuthUser> signInAsDemo() =>
      throw UnimplementedError('Configure Firebase first');
}
