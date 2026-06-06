import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  static const Duration _requestTimeout = Duration(seconds: 6);
  static const Duration _logoutTimeout = Duration(seconds: 3);

  static const String _connectionMessage =
      'Tidak bisa terhubung ke server. Pastikan Laravel, MySQL, dan IP API benar.';

  Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return {'success': false, 'message': 'Response server tidak valid'};
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/register');

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'role': role,
              'phone': phone,
            }),
          )
          .timeout(_requestTimeout);

      final body = _decodeResponse(response);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'user': UserModel.fromJson(body['data']['user']),
          'token': body['data']['token'],
          'message': body['message'],
        };
      }

      return {'success': false, 'message': body['message'] ?? 'Register gagal'};
    } on TimeoutException {
      return {'success': false, 'message': _connectionMessage};
    } catch (_) {
      return {'success': false, 'message': _connectionMessage};
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/login');

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_requestTimeout);

      final body = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': UserModel.fromJson(body['data']['user']),
          'token': body['data']['token'],
          'message': body['message'],
        };
      }

      return {'success': false, 'message': body['message'] ?? 'Login gagal'};
    } on TimeoutException {
      return {'success': false, 'message': _connectionMessage};
    } catch (_) {
      return {'success': false, 'message': _connectionMessage};
    }
  }

  Future<Map<String, dynamic>> loginWithGoogle({
    required String idToken,
    required String role,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/google-login');

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'id_token': idToken, 'role': role}),
          )
          .timeout(_requestTimeout);

      final body = _decodeResponse(response);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'user': UserModel.fromJson(body['data']['user']),
          'token': body['data']['token'],
          'message': body['message'],
        };
      }

      return {
        'success': false,
        'message': body['message'] ?? 'Login Google gagal',
      };
    } on TimeoutException {
      return {'success': false, 'message': _connectionMessage};
    } catch (_) {
      return {'success': false, 'message': _connectionMessage};
    }
  }

  Future<UserModel?> me(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/me');

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final body = _decodeResponse(response);
        return UserModel.fromJson(body['data']['user']);
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout(String token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/logout');

    try {
      await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_logoutTimeout);
    } catch (_) {
      // Abaikan error logout dari server.
      // Token lokal tetap akan dihapus oleh AuthProvider.
    }
  }
}
