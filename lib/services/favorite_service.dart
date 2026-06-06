import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';
import '../models/kost_model.dart';

class FavoriteService {
  Future<List<KostModel>> getFavorites({required String token}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/favorites');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];

      if (data is List) {
        return data
            .where((item) {
              final mapItem = Map<String, dynamic>.from(item as Map);
              return mapItem['kost'] != null;
            })
            .map((item) {
              final mapItem = Map<String, dynamic>.from(item as Map);
              return KostModel.fromJson(
                Map<String, dynamic>.from(mapItem['kost'] as Map),
              );
            })
            .toList();
      }

      return [];
    }

    throw Exception(body['message'] ?? 'Gagal mengambil data favorite');
  }

  Future<bool> isFavorite({required String token, required int kostId}) async {
    final favorites = await getFavorites(token: token);

    return favorites.any((kost) => kost.id == kostId);
  }

  Future<Map<String, dynamic>> addFavorite({
    required String token,
    required int kostId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/favorites/$kostId');

    final response = await http.post(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Kost berhasil ditambahkan ke favorite',
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menambahkan favorite',
    };
  }

  Future<Map<String, dynamic>> removeFavorite({
    required String token,
    required int kostId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/favorites/$kostId');

    final response = await http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Kost berhasil dihapus dari favorite',
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menghapus favorite',
    };
  }
}
