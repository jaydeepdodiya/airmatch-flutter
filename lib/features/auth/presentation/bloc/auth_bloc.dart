import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/env_config.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up_with_email.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository repository,
    required SignInWithGoogle signInWithGoogle,
    required SignInWithEmail signInWithEmail,
    required SignUpWithEmail signUpWithEmail,
    required SignOut signOut,
    required bool firebaseReady,
  })  : _repository = repository,
        _signInWithGoogle = signInWithGoogle,
        _signInWithEmail = signInWithEmail,
        _signUpWithEmail = signUpWithEmail,
        _signOut = signOut,
        _firebaseReady = firebaseReady,
        super(AuthState(firebaseReady: firebaseReady)) {
    on<AuthStarted>(_onStarted);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthEmailSignInRequested>(_onEmailSignIn);
    on<AuthEmailSignUpRequested>(_onEmailSignUp);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthDevBypassRequested>(_onDevBypass);
    on<_AuthUserChanged>(_onUserChanged);
  }

  final AuthRepository _repository;
  final SignInWithGoogle _signInWithGoogle;
  final SignInWithEmail _signInWithEmail;
  final SignUpWithEmail _signUpWithEmail;
  final SignOut _signOut;
  final bool _firebaseReady;
  StreamSubscription<AuthUser?>? _authSubscription;
  bool _demoSession = false;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    if (!_firebaseReady) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage:
              'Firebase not configured. Run: flutterfire configure',
        ),
      );
      return;
    }

    await _authSubscription?.cancel();
    _authSubscription = _repository.authStateChanges.listen(
      (user) => add(_AuthUserChanged(user)),
    );

    final user = _repository.currentUser;
    if (user != null) {
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
      await _repository.syncProfileToBackend();
    } else {
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    }
  }

  void _onUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) {
    if (_demoSession) return;

    if (event.user != null) {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: event.user,
          isLoading: false,
          errorMessage: null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          user: null,
          isLoading: false,
        ),
      );
    }
  }

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!_firebaseReady) return;
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final user = await _signInWithGoogle();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: _mapAuthError(error),
        ),
      );
    }
  }

  Future<void> _onEmailSignIn(
    AuthEmailSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!_firebaseReady) return;
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final user = await _signInWithEmail(
        email: event.email,
        password: event.password,
      );
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: _mapAuthError(error),
        ),
      );
    }
  }

  Future<void> _onEmailSignUp(
    AuthEmailSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!_firebaseReady) return;
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final user = await _signUpWithEmail(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      );
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: _mapAuthError(error),
        ),
      );
    }
  }

  Future<void> _onDevBypass(
    AuthDevBypassRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!EnvConfig.isDevelopment) return;

    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      _demoSession = true;
      final user = await _repository.signInAsDemo();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
          errorMessage: null,
        ),
      );
    } catch (error) {
      _demoSession = false;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: _mapAuthError(error),
        ),
      );
    }
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _demoSession = false;
    await _signOut();
    emit(state.copyWith(status: AuthStatus.unauthenticated, user: null));
  }

  String _mapAuthError(Object error) {
    final message = error.toString();
    if (message.contains('CONFIGURATION_NOT_FOUND')) {
      return 'Firebase Authentication is not set up yet. '
          'Open Firebase Console → Authentication → Get started, '
          'or tap "Continue as Demo" below (requires backend SKIP_AUTH=true).';
    }
    return message;
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
