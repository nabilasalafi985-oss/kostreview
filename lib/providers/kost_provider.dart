import 'package:flutter/material.dart';

import '../models/kost_model.dart';
import '../services/kost_service.dart';

class KostProvider extends ChangeNotifier {
  final KostService _kostService = KostService();

  List<KostModel> _kosts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<KostModel> get kosts => _kosts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchKosts({String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _kostService
          .getKosts(search: search)
          .timeout(const Duration(seconds: 10));

      _kosts = result;
    } catch (_) {
      _kosts = [];
      _errorMessage =
          'Gagal mengambil data kost. Pastikan Laravel aktif dan IP API benar.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
