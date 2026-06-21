import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/entities/auth_user.dart';
import '../models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<AuthUser?> get authStateChanges;

  AuthUser? get currentUser;

  Future<AuthUser> signInWithGoogle();

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> signOut();

  Future<void> syncProfileToBackend(AuthUser user);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required DioClient dioClient,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _dio = dioClient;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final DioClient _dio;

  @override
  Stream<AuthUser?> get authStateChanges {
    return _auth.authStateChanges().map(_mapUser);
  }

  @override
  AuthUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<AuthUser> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in cancelled');
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _auth.signInWithCredential(credential);
    final user = _mapUser(result.user);
    if (user == null) throw Exception('Google sign-in failed');
    return user;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _mapUser(result.user);
    if (user == null) throw Exception('Email sign-in failed');
    return user;
  }

  @override
  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user?.updateDisplayName(displayName);
    final user = _mapUser(_auth.currentUser);
    if (user == null) throw Exception('Sign-up failed');
    return user;
  }

  @override
  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  @override
  Future<void> syncProfileToBackend(AuthUser user) async {
    await _dio.put(
      '/api/users/me',
      data: {
        'displayName': user.displayName,
        'email': user.email,
        'photoUrl': user.photoUrl,
        'emailVerified': user.emailVerified,
      },
    );
  }

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUserModel.fromFirebase(user);
  }
}
