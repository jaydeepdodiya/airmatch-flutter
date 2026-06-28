import '../../domain/entities/auth_user.dart';
import '../../domain/entities/demo_auth.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<AuthUser?> get authStateChanges => _remote.authStateChanges;

  @override
  AuthUser? get currentUser => _remote.currentUser;

  @override
  Future<AuthUser> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    await _remote.syncProfileToBackend(user);
    return user;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signInWithEmail(
      email: email,
      password: password,
    );
    await _remote.syncProfileToBackend(user);
    return user;
  }

  @override
  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final user = await _remote.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    await _remote.syncProfileToBackend(user);
    return user;
  }

  @override
  Future<void> signOut() => _remote.signOut();

  @override
  Future<void> syncProfileToBackend() async {
    final user = currentUser;
    if (user != null) {
      await _remote.syncProfileToBackend(user);
    }
  }

  @override
  Future<AuthUser> signInAsDemo() async {
    const user = DemoAuth.user;
    await _remote.syncProfileToBackend(user);
    return user;
  }
}
