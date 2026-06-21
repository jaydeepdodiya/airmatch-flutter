import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.uid,
    required super.email,
    required super.displayName,
    super.photoUrl,
    super.emailVerified,
  });

  factory AuthUserModel.fromFirebase(User user) {
    return AuthUserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? user.email?.split('@').first ?? 'Traveler',
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
    );
  }
}
