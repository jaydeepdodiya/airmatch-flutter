import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/features/auth/domain/entities/auth_user.dart';
import 'package:airmatch/features/auth/domain/repositories/auth_repository.dart';
import 'package:airmatch/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:airmatch/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:airmatch/features/auth/domain/usecases/sign_out.dart';
import 'package:airmatch/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:airmatch/features/auth/presentation/bloc/auth_bloc.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late AuthBloc bloc;

  const testUser = AuthUser(
    uid: 'uid-1',
    email: 'test@airmatch.dev',
    displayName: 'Test User',
  );

  setUp(() {
    repository = _MockAuthRepository();
    when(() => repository.authStateChanges).thenAnswer((_) => const Stream.empty());
    when(() => repository.currentUser).thenReturn(null);
    bloc = AuthBloc(
      repository: repository,
      signInWithGoogle: SignInWithGoogle(repository),
      signInWithEmail: SignInWithEmail(repository),
      signUpWithEmail: SignUpWithEmail(repository),
      signOut: SignOut(repository),
      firebaseReady: true,
    );
  });

  tearDown(() => bloc.close());

  blocTest<AuthBloc, AuthState>(
    'emits unauthenticated when no current user on start',
    build: () => bloc,
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'emits authenticated after Google sign-in',
    build: () {
      when(() => repository.signInWithGoogle()).thenAnswer((_) async => testUser);
      return bloc;
    },
    act: (bloc) => bloc.add(const AuthGoogleSignInRequested()),
    expect: () => [
      const AuthState(isLoading: true, firebaseReady: true),
      const AuthState(
        status: AuthStatus.authenticated,
        user: testUser,
        firebaseReady: true,
      ),
    ],
  );
}
