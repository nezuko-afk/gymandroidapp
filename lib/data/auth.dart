import 'package:zcatalyst_sdk/zcatalyst_sdk.dart';

import '../core/config.dart';

/// Abstraction over sign-in so screens and tests don't touch the SDK.
abstract class AuthService {
  Future<void> init();
  Future<bool> isSignedIn();
  Future<void> signIn();
  Future<void> signOut();
  Future<String?> accessToken();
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
}
