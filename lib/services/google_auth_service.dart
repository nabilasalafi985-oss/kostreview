import 'package:google_sign_in/google_sign_in.dart';

import '../core/api_config.dart';

class GoogleAuthService {
  bool _isInitialized = false;

  Future<void> _initialize() async {
    if (_isInitialized) return;

    final serverClientId = ApiConfig.googleServerClientId.trim();

    await GoogleSignIn.instance.initialize(
      serverClientId: serverClientId.isEmpty ? null : serverClientId,
    );

    _isInitialized = true;
  }

  Future<String> signInAndGetIdToken() async {
    await _initialize();

    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw Exception('Google Sign-In belum didukung di platform ini.');
    }

    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw Exception(
        'Token Google tidak tersedia. Isi GOOGLE_SERVER_CLIENT_ID dengan Web OAuth Client ID.',
      );
    }

    return idToken;
  }

  Future<void> signOut() async {
    try {
      await _initialize();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Google sign-out should not block local logout.
    }
  }
}
