import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_config.dart';
import '../models/kost_model.dart';

class FacilityService {
  Future<List<FacilityModel>> getFacilities() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/facilities');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];

      if (data is List) {
        return data
            .map(
              (item) => FacilityModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }

      return [];
    }

    throw Exception(body['message'] ?? 'Gagal mengambil data fasilitas');
  }
}
