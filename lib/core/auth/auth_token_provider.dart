abstract class AuthTokenProvider {
  Future<String?> getIdToken({bool forceRefresh = false});
}
