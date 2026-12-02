import 'package:zcatalyst_sdk/zcatalyst_sdk.dart';

import '../core/config.dart';

/// Abstraction over sign-in so screens and tests don't touch the SDK.
abstract class AuthService {
  Future<void> init();
  Future<bool> isSignedIn();
  Future<void> signIn();
  Future<void> signOut();
  Future<String?> accessToken();

  /// Creates an account; Catalyst emails a link to set a password. Throws
  /// [AuthException] with a friendly message on failure.
  Future<void> signUp({required String firstName, required String email, String? lastName});

  /// Email of the signed-in user, or null if unknown (offline, signed out).
  Future<String?> currentEmail();
}

/// A sign-in/sign-up failure with a message that's safe to show users.
class AuthException implements Exception {
  const AuthException(this.message, {this.cancelled = false});
  final String message;
  final bool cancelled;
  @override
  String toString() => message;
}

/// Turns SDK errors into short user-facing text. Raw codes stay in logs.
AuthException friendlyAuthError(Object e, {bool signUp = false}) {
  final raw = (e is ZCatalystException ? '${e.code} ${e.getErrorMessage() ?? ''}' : '$e').toLowerCase();
  if (raw.contains('cancel')) return const AuthException('Sign-in was cancelled.', cancelled: true);
  if (raw.contains('socket') || raw.contains('network') || raw.contains('host lookup') || raw.contains('timed out')) {
    return const AuthException("You're offline. Connect to the internet and try again.");
  }
  if (signUp && (raw.contains('already') || raw.contains('exist') || raw.contains('duplicate'))) {
    return const AuthException('That email already has an account. Sign in instead.');
  }
  if (signUp && raw.contains('email')) return const AuthException("That email doesn't look right.");
  return AuthException(
    signUp ? "Couldn't create your account. Please try again." : "Sign-in didn't complete. Please try again.",
  );
}

/// Catalyst Authentication. `login()` opens Catalyst's hosted sign-in page in
/// a browser tab; which methods it offers (Google, email OTP) is set in the
/// Catalyst console under Authentication → Social Logins / Public Signup.
///
/// Init reads android/app/src/main/assets/`app_configuration_<env>.properties`,
/// downloaded from the Catalyst console (see README).
class CatalystAuthService implements AuthService {
  bool _ready = false;

  @override
  Future<void> init() async {
    if (_ready) return;
    await ZCatalystApp.init(
      environment: AppConfig.isProduction ? ZCatalystEnvironment.PRODUCTION : ZCatalystEnvironment.DEVELOPMENT,
    );
    _ready = true;
  }

  @override
  Future<bool> isSignedIn() async {
    await init();
    return ZCatalystApp.getInstance().isUserLoggedIn();
  }

  @override
  Future<void> signIn() async {
    await init();
    await ZCatalystApp.getInstance().login();
  }

  @override
  Future<void> signOut() async {
    await init();
    await ZCatalystApp.getInstance().logout();
  }

  @override
  Future<String?> accessToken() async {
    await init();
    try {
      return await ZCatalystApp.getInstance().getAccessToken();
    } on ZCatalystException {
      return null; // treated as signed out by the API (401)
    }
  }

  @override
  Future<void> signUp({required String firstName, required String email, String? lastName}) async {
    await init();
    final app = ZCatalystApp.getInstance();
    try {
      await app.signUp(app.newUser(firstName: firstName, emailId: email, lastName: lastName));
    } catch (e) {
      throw friendlyAuthError(e, signUp: true);
    }
  }

  @override
  Future<String?> currentEmail() async {
    await init();
    try {
      final (_, user) = await ZCatalystApp.getInstance().getCurrentUser();
      return user.emailId;
    } catch (_) {
      return null;
    }
  }
}
