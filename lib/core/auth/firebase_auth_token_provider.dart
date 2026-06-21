import 'package:firebase_auth/firebase_auth.dart';

import 'auth_token_provider.dart';

class FirebaseAuthTokenProvider implements AuthTokenProvider {
  FirebaseAuthTokenProvider(this._auth);

  final FirebaseAuth _auth;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }
}
