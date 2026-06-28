import 'auth_user.dart';

/// Matches backend `requireAuth` when `SKIP_AUTH=true`.
abstract final class DemoAuth {
  static const user = AuthUser(
    uid: 'demo-user',
    email: 'demo@airmatch.dev',
    displayName: 'Demo Traveler',
    emailVerified: true,
  );
}
