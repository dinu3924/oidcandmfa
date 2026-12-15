import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  FlutterAppAuth appAuth = FlutterAppAuth();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  Future<void> login() async {
    debugPrint('1. Starting Auth0 login');

    try {
      final result = await appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          'egXEToMQ4l3K1YkaLRxMmrLfOkfwSMM4',
          'com.example.fltoidc://dev-5hbxtf1y57v386nl.us.auth0.com/android/com.example.fltoidc/callback',
          discoveryUrl: 'https://dev-5hbxtf1y57v386nl.us.auth0.com/.well-known/openid-configuration',
          scopes: ['openid', 'profile', 'email', 'offline_access'],
          // promptValues: ['login'],
        ),
      );

      if (result.idToken != null) {
        debugPrint('ID Token: ${result.idToken}');
        await secureStorage.write(key: 'id_token', value: result.idToken);
      }

      if (result.accessToken != null) {
        await secureStorage.write(
          key: 'access_token',
          value: result.accessToken,
        );
      }

      if (result.refreshToken != null) {
        await secureStorage.write(
          key: 'refresh_token',
          value: result.refreshToken,
        );
      }

      if (result.accessTokenExpirationDateTime != null) {
        await secureStorage.write(
          key: 'access_token_expiry',
          value: result.accessTokenExpirationDateTime!.toIso8601String(),
        );
      }

      debugPrint('2. Authorization completed');
      debugPrint('3. ID token received: ${result.idToken != null}');
      if (result.idToken != null) {}
      debugPrint('4. Access token received: ${result.accessToken != null}');
      debugPrint('5. Refresh token received: ${result.refreshToken != null}');
    } on FlutterAppAuthUserCancelledException catch (e) {
      debugPrint('AUTH FLOW CANCELLED: $e');
    } catch (e, stackTrace) {
      debugPrint('AUTH ERROR: $e');
      debugPrint('$stackTrace');
    }
  }

  Future<void> logout() async {
    try {
      final idToken = await secureStorage.read(key: 'id_token');

      await appAuth.endSession(
        EndSessionRequest(
          idTokenHint: idToken,
          postLogoutRedirectUrl: 'com.example.fltoidc://dev-5hbxtf1y57v386nl.us.auth0.com/android/com.example.fltoidc/callback',
          discoveryUrl: 'https://dev-5hbxtf1y57v386nl.us.auth0.com/.well-known/openid-configuration',
        ),
      );

      await secureStorage.delete(key: 'id_token');
      await secureStorage.delete(key: 'access_token');
      await secureStorage.delete(key: 'refresh_token');
      await secureStorage.delete(key: 'access_token_expiry');
    } catch (e) {
      print('Logout failed: $e');
      rethrow;
    }
  }

  Future<String?> getAccessToken() async {
    return await secureStorage.read(key: 'access_token');
  }

  Future<String?> getIdToken() async {
    return await secureStorage.read(key: 'id_token');
  }

  Future<String?> getRefreshToken() async {
    return await secureStorage.read(key: 'refresh_token');
  }
}
