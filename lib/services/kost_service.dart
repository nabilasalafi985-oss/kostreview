import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../core/api_config.dart';
import '../models/kost_model.dart';

class KostService {
  Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return {'success': false, 'message': 'Response server tidak valid'};
    }
  }

  Future<List<KostModel>> getKosts({String? search}) async {
    final queryParameters = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/kosts').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      final data = body['data'];

      if (data is List) {
        return data.map((item) {
          return KostModel.fromJson(Map<String, dynamic>.from(item as Map));
        }).toList();
      }

      return [];
    }

    throw Exception(body['message'] ?? 'Gagal mengambil data kost');
  }

  Future<KostModel> getKostDetail(int id) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/kosts/$id');

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      return KostModel.fromJson(Map<String, dynamic>.from(body['data'] as Map));
    }

    throw Exception(body['message'] ?? 'Gagal mengambil detail kost');
  }

  Future<Map<String, dynamic>> createKost({
    required String token,
    required String name,
    required String address,
    required String city,
    required int price,
    required String description,
    required String rules,
    required String status,
    required List<int> facilityIds,
    List<XFile> images = const [],
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/kosts');

    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    request.fields['name'] = name;
    request.fields['address'] = address;
    request.fields['city'] = city;
    request.fields['price'] = price.toString();
    request.fields['description'] = description;
    request.fields['rules'] = rules;
    request.fields['status'] = status;

    for (var i = 0; i < facilityIds.length; i++) {
      request.fields['facility_ids[$i]'] = facilityIds[i].toString();
    }

    for (var i = 0; i < images.length; i++) {
      request.files.add(
        await http.MultipartFile.fromPath('images[$i]', images[i].path),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final body = _decodeResponse(response);

    if (response.statusCode == 201) {
      return {
        'success': true,
        'message': body['message'] ?? 'Kost berhasil ditambahkan',
        'data': body['data'],
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menambahkan kost',
    };
  }

  Future<Map<String, dynamic>> updateKost({
    required String token,
    required int kostId,
    required String name,
    required String address,
    required String city,
    required int price,
    required String description,
    required String rules,
    required String status,
    required List<int> facilityIds,
    List<XFile> images = const [],
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/kosts/$kostId');

    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    request.fields['name'] = name;
    request.fields['address'] = address;
    request.fields['city'] = city;
    request.fields['price'] = price.toString();
    request.fields['description'] = description;
    request.fields['rules'] = rules;
    request.fields['status'] = status;

    for (var i = 0; i < facilityIds.length; i++) {
      request.fields['facility_ids[$i]'] = facilityIds[i].toString();
    }

    for (var i = 0; i < images.length; i++) {
      request.files.add(
        await http.MultipartFile.fromPath('images[$i]', images[i].path),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Kost berhasil diperbarui',
        'data': body['data'],
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal memperbarui kost',
    };
  }

  Future<Map<String, dynamic>> deleteKost({
    required String token,
    required int kostId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/kosts/$kostId');

    final response = await http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Kost berhasil dihapus',
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menghapus kost',
    };
  }

  Future<Map<String, dynamic>> deleteKostImage({
    required String token,
    required int imageId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/kost-images/$imageId');

    final response = await http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final body = _decodeResponse(response);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': body['message'] ?? 'Foto berhasil dihapus',
      };
    }

    return {
      'success': false,
      'message': body['message'] ?? 'Gagal menghapus foto',
    };
  }
}
