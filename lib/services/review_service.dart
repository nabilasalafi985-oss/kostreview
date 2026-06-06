import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';

class ReviewService {
  Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return {'success': false, 'message': 'Response server tidak valid'};
    }
  }

  Future<Map<String, dynamic>> addReview({
    required String token,
    required int kostId,
    required int rating,
    required int wifiRating,
    required int securityRating,
    required int cleanlinessRating,
    required String comment,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/kosts/$kostId/reviews');

    final response = await http
        .post(
          uri,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'rating': rating,
            'wifi_rating': wifiRating,
            'security_rating': securityRating,
            'cleanliness_rating': cleanlinessRating,
            'comment': comment,
          }),
        )
        .timeout(const Duration(seconds: 10));

    final body = _decodeResponse(response);

    if (response.statusCode == 201) {
      return {
        'success': true,
        'message': body['message'] ?? 'Review berhasil ditambahkan',
        'data': body['data'],
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menambahkan review',
    };
  }

  Future<Map<String, dynamic>> updateReview({
    required String token,
    required int reviewId,
    required int rating,
    required int wifiRating,
    required int securityRating,
    required int cleanlinessRating,
    required String comment,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reviews/$reviewId');

    final response = await http
        .put(
          uri,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'rating': rating,
            'wifi_rating': wifiRating,
            'security_rating': securityRating,
            'cleanliness_rating': cleanlinessRating,
            'comment': comment,
          }),
        )
        .timeout(const Duration(seconds: 10));

    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Review berhasil diperbarui',
        'data': body['data'],
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal memperbarui review',
    };
  }

  Future<Map<String, dynamic>> deleteReview({
    required String token,
    required int reviewId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reviews/$reviewId');

    final response = await http
        .delete(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Review berhasil dihapus',
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menghapus review',
    };
  }
}
