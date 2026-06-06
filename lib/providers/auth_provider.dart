import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/google_auth_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  static const String _tokenKey = 'token';

  final AuthService _authService = AuthService();
  final GoogleAuthService _googleAuthService = GoogleAuthService();

  UserModel? _user;
  String? _token;
  bool _isInitializing = true;
  bool _isLoading = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null && _user != null;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);

      if (savedToken == null || savedToken.isEmpty) {
        return;
      }

      _token = savedToken;

      final userData = await _authService.me(savedToken);

      if (userData == null) {
        _token = null;
        await prefs.remove(_tokenKey);
        return;
      }

      _user = userData;
      unawaited(
        NotificationService.instance.syncTokenWithServer(authToken: savedToken),
      );
    } catch (_) {
      _user = null;
      _token = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    if (_isLoading) {
      return {'success': false, 'message': 'Permintaan login sedang diproses.'};
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);

      if (result['success'] == true) {
        _user = result['user'] as UserModel;
        _token = result['token'] as String;

        await _saveToken(_token!);
        unawaited(
          NotificationService.instance.syncTokenWithServer(authToken: _token!),
        );
      }

      return result;
    } catch (_) {
      return {
        'success': false,
        'message': 'Login gagal. Coba cek koneksi API Laravel.',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    if (_isLoading) {
      return {
        'success': false,
        'message': 'Permintaan register sedang diproses.',
      };
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
      );

      if (result['success'] == true) {
        _user = result['user'] as UserModel;
        _token = result['token'] as String;

        await _saveToken(_token!);
        unawaited(
          NotificationService.instance.syncTokenWithServer(authToken: _token!),
        );
      }

      return result;
    } catch (_) {
      return {
        'success': false,
        'message': 'Register gagal. Coba cek koneksi API Laravel.',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> loginWithGoogle({required String role}) async {
    if (_isLoading) {
      return {'success': false, 'message': 'Permintaan login sedang diproses.'};
    }

    _isLoading = true;
    notifyListeners();

    try {
      final idToken = await _googleAuthService.signInAndGetIdToken();

      final result = await _authService.loginWithGoogle(
        idToken: idToken,
        role: role,
      );

      if (result['success'] == true) {
        _user = result['user'] as UserModel;
        _token = result['token'] as String;

        await _saveToken(_token!);
        unawaited(
          NotificationService.instance.syncTokenWithServer(authToken: _token!),
        );
      }

      return result;
    } catch (error) {
      return {'success': false, 'message': _googleErrorMessage(error)};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _googleErrorMessage(Object error) {
    final text = error.toString().toLowerCase();

    if (text.contains('canceled') || text.contains('cancelled')) {
      return 'Login Google dibatalkan.';
    }

    if (text.contains('clientconfiguration') ||
        text.contains('configuration') ||
        text.contains('serverclientid')) {
      return 'Konfigurasi Google Sign-In belum benar. Cek Web Client ID, package name, dan SHA-1.';
    }

    return 'Login Google gagal. Coba lagi.';
  }

  Future<void> refreshUser() async {
    if (_token == null) return;

    try {
      final userData = await _authService.me(_token!);

      if (userData != null) {
        _user = userData;
        notifyListeners();
      }
    } catch (_) {
      // biarkan kosong agar tidak crash
    }
  }

  Future<void> logout() async {
    final oldToken = _token;

    _user = null;
    _token = null;
    _isInitializing = false;
    _isLoading = false;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);

    if (oldToken != null) {
      unawaited(
        NotificationService.instance.removeTokenFromServer(authToken: oldToken),
      );
      unawaited(_authService.logout(oldToken));
    }

    unawaited(NotificationService.instance.disposeTokenSync());
    unawaited(_googleAuthService.signOut());
  }
}
