import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.emailVerified = false,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool emailVerified;

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl, emailVerified];
}
