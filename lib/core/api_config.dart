import 'package:http/http.dart' as http;

class ApiConfig {
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String _storageUrlOverride = String.fromEnvironment(
    'STORAGE_URL',
    defaultValue: '',
  );

  static const String _apiHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: '192.168.30.42',
  );

  static const String _apiPort = String.fromEnvironment(
    'API_PORT',
    defaultValue: '8000',
  );

  static const String _phoneBaseUrl = 'http://$_apiHost:$_apiPort/api';
  static const String _emulatorBaseUrl = 'http://10.0.2.2:$_apiPort/api';

  static String _activeBaseUrl = _apiBaseUrlOverride == ''
      ? _phoneBaseUrl
      : _apiBaseUrlOverride;

  static String _activeStorageUrl = _storageUrlOverride == ''
      ? _storageUrlFromBaseUrl(_activeBaseUrl)
      : _storageUrlOverride;

  static String get baseUrl => _activeBaseUrl;
  static String get storageUrl => _activeStorageUrl;

  // Isi dengan Web OAuth Client ID dari Google Cloud/Firebase.
  // Bisa juga dikirim saat run:
  // flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static Future<void> initialize() async {
    if (_apiBaseUrlOverride.isNotEmpty) {
      _setActiveBaseUrl(_apiBaseUrlOverride);
      return;
    }

    for (final candidate in [_phoneBaseUrl, _emulatorBaseUrl]) {
      if (await _canReach(candidate)) {
        _setActiveBaseUrl(candidate);
        return;
      }
    }

    _setActiveBaseUrl(_phoneBaseUrl);
  }

  static Future<bool> _canReach(String baseUrl) async {
    try {
      final response = await http
          .get(
            Uri.parse('${_trimTrailingSlash(baseUrl)}/kosts'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(milliseconds: 1500));

      return response.statusCode >= 200 && response.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  static void _setActiveBaseUrl(String baseUrl) {
    _activeBaseUrl = _trimTrailingSlash(baseUrl);
    _activeStorageUrl = _storageUrlOverride == ''
        ? _storageUrlFromBaseUrl(_activeBaseUrl)
        : _trimTrailingSlash(_storageUrlOverride);
  }

  static String _storageUrlFromBaseUrl(String baseUrl) {
    final trimmedBaseUrl = _trimTrailingSlash(baseUrl);

    if (trimmedBaseUrl.endsWith('/api')) {
      return '${trimmedBaseUrl.substring(0, trimmedBaseUrl.length - 4)}/storage';
    }

    return '$trimmedBaseUrl/storage';
  }

  static String _trimTrailingSlash(String value) {
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }
}
