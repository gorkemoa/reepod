import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/logger_util.dart';

/// Basit kimlik doğrulama servisleri (register/login) için
class AuthService {
  static String get _baseUrl => ApiConfig.takaslyBaseUrl;

  /// Basic Auth header üretir
  static Map<String, String> _buildBasicAuthHeader(
    String username,
    String password,
  ) {
    final credentials = base64Encode(utf8.encode('$username:$password'));
    return {
      'Authorization': 'Basic $credentials',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  /// Kullanıcı kaydı
  /// Geri dönüş: API'den gelen map (success, success_message, data vs.)
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required bool policy,
    required bool kvkk,
  }) async {
    final endpoint = Uri.parse('$_baseUrl/service/auth/register');
    final headers = _buildBasicAuthHeader(
      ApiConfig.takaslyBasicUser,
      ApiConfig.takaslyBasicPass,
    );
    const String version = '1.0.0';
    const String platform = 'android';

    final body = jsonEncode(<String, dynamic>{
      'userFirstname': firstName,
      'userLastname': lastName,
      'userEmail': email,
      'userPassword': password,
      'version': version,
      'platform': platform,
      'policy': policy,
      'kvkk': kvkk,
    });

    LoggerUtil.apiCall(
      endpoint.toString(),
      'POST',
      params: {
        'userEmail': email,
        'userFirstname': firstName,
        'userLastname': lastName,
      },
    );

    try {
      final response = await http
          .post(endpoint, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      LoggerUtil.apiResponse(
        endpoint.toString(),
        response.statusCode,
        response: response.body,
      );

      // 2xx başarı
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }

      // 410 başarı kabul
      if (response.statusCode == 410) {
        try {
          return json.decode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return <String, dynamic>{'error': false, 'success': true};
        }
      }

      // 417 görünür hata
      if (response.statusCode == 417) {
        final parsed = _safeParse(response.body);
        final message = _extractMessage(parsed, fallback: 'Beklenti başarısız');
        throw AuthException(message);
      }

      // Diğer durumlar
      final parsed = _safeParse(response.body);
      final message = _extractMessage(
        parsed,
        fallback: 'HTTP Hatası: ${response.statusCode}',
      );
      throw AuthException(message);
    } catch (e, st) {
      LoggerUtil.error('Register çağrısı hata', e, st);
      if (e is AuthException) rethrow;
      throw AuthException('Beklenmedik hata: $e');
    }
  }

  /// Kullanıcı girişi
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final endpoint = Uri.parse('$_baseUrl/service/auth/login');
    final headers = _buildBasicAuthHeader(
      ApiConfig.takaslyBasicUser,
      ApiConfig.takaslyBasicPass,
    );
    const String version = '1.0.0';
    const String platform = 'android';

    final body = jsonEncode(<String, dynamic>{
      'userEmail': email,
      'userPassword': password,
      'version': version,
      'platform': platform,
    });

    LoggerUtil.apiCall(
      endpoint.toString(),
      'POST',
      params: {'userEmail': email},
    );

    try {
      final response = await http
          .post(endpoint, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      LoggerUtil.apiResponse(
        endpoint.toString(),
        response.statusCode,
        response: response.body,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }

      if (response.statusCode == 410) {
        try {
          return json.decode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return <String, dynamic>{'error': false, 'success': true};
        }
      }

      if (response.statusCode == 417) {
        final parsed = _safeParse(response.body);
        final message = _extractMessage(parsed, fallback: 'Beklenti başarısız');
        throw AuthException(message);
      }

      final parsed = _safeParse(response.body);
      final message = _extractMessage(
        parsed,
        fallback: 'HTTP Hatası: ${response.statusCode}',
      );
      throw AuthException(message);
    } catch (e, st) {
      LoggerUtil.error('Login çağrısı hata', e, st);
      if (e is AuthException) rethrow;
      throw AuthException('Beklenmedik hata: $e');
    }
  }

  /// Kod doğrulama
  static Future<Map<String, dynamic>> verifyCode({
    required String code,
    required String codeToken,
  }) async {
    final endpoint = Uri.parse('$_baseUrl/service/auth/code/checkCode');
    final headers = _buildBasicAuthHeader(
      ApiConfig.takaslyBasicUser,
      ApiConfig.takaslyBasicPass,
    );
    final body = jsonEncode(<String, dynamic>{
      'code': code,
      'codeToken': codeToken,
    });

    LoggerUtil.apiCall(
      endpoint.toString(),
      'POST',
      params: {'codeToken': codeToken},
    );

    try {
      final response = await http
          .post(endpoint, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      LoggerUtil.apiResponse(
        endpoint.toString(),
        response.statusCode,
        response: response.body,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }

      if (response.statusCode == 410) {
        try {
          return json.decode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return <String, dynamic>{'error': false, 'success': true};
        }
      }

      if (response.statusCode == 417) {
        final parsed = _safeParse(response.body);
        final message = _extractMessage(parsed, fallback: 'Beklenti başarısız');
        throw AuthException(message);
      }

      final parsed = _safeParse(response.body);
      final message = _extractMessage(
        parsed,
        fallback: 'HTTP Hatası: ${response.statusCode}',
      );
      throw AuthException(message);
    } catch (e, st) {
      LoggerUtil.error('Verify code çağrısı hata', e, st);
      if (e is AuthException) rethrow;
      throw AuthException('Beklenmedik hata: $e');
    }
  }

  /// Doğrulama kodunu tekrar gönder
  static Future<Map<String, dynamic>> againSendCode({
    required String userToken,
  }) async {
    final endpoint = Uri.parse('$_baseUrl/service/auth/code/againSendCode');
    final headers = _buildBasicAuthHeader(
      ApiConfig.takaslyBasicUser,
      ApiConfig.takaslyBasicPass,
    );
    final body = jsonEncode(<String, dynamic>{'userToken': userToken});

    LoggerUtil.apiCall(
      endpoint.toString(),
      'POST',
      params: {'userToken': userToken},
    );

    try {
      final response = await http
          .post(endpoint, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      LoggerUtil.apiResponse(
        endpoint.toString(),
        response.statusCode,
        response: response.body,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }

      if (response.statusCode == 410) {
        try {
          return json.decode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return <String, dynamic>{'error': false, 'success': true};
        }
      }

      if (response.statusCode == 417) {
        final parsed = _safeParse(response.body);
        final message = _extractMessage(parsed, fallback: 'Beklenti başarısız');
        throw AuthException(message);
      }

      final parsed = _safeParse(response.body);
      final message = _extractMessage(
        parsed,
        fallback: 'HTTP Hatası: ${response.statusCode}',
      );
      throw AuthException(message);
    } catch (e, st) {
      LoggerUtil.error('Again send code çağrısı hata', e, st);
      if (e is AuthException) rethrow;
      throw AuthException('Beklenmedik hata: $e');
    }
  }

  /// Şifre güncelleme (forgot password flow)
  static Future<Map<String, dynamic>> updatePassword({
    required String passToken,
    required String password,
    required String passwordAgain,
  }) async {
    final endpoint = Uri.parse(
      '$_baseUrl/service/auth/forgotPassword/updatePass',
    );
    final headers = _buildBasicAuthHeader(
      ApiConfig.takaslyBasicUser,
      ApiConfig.takaslyBasicPass,
    );
    final body = jsonEncode(<String, dynamic>{
      'passToken': passToken,
      'password': password,
      'passwordAgain': passwordAgain,
    });

    LoggerUtil.apiCall(
      endpoint.toString(),
      'POST',
      params: {'passToken': passToken},
    );

    try {
      final response = await http
          .post(endpoint, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      LoggerUtil.apiResponse(
        endpoint.toString(),
        response.statusCode,
        response: response.body,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }

      if (response.statusCode == 410) {
        try {
          return json.decode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return <String, dynamic>{'error': false, 'success': true};
        }
      }

      if (response.statusCode == 417) {
        final parsed = _safeParse(response.body);
        final message = _extractMessage(parsed, fallback: 'Beklenti başarısız');
        throw AuthException(message);
      }

      final parsed = _safeParse(response.body);
      final message = _extractMessage(
        parsed,
        fallback: 'HTTP Hatası: ${response.statusCode}',
      );
      throw AuthException(message);
    } catch (e, st) {
      LoggerUtil.error('Update password çağrısı hata', e, st);
      if (e is AuthException) rethrow;
      throw AuthException('Beklenmedik hata: $e');
    }
  }

  static Map<String, dynamic> _safeParse(String body) {
    try {
      return json.decode(body) as Map<String, dynamic>;
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static String _extractMessage(
    Map<String, dynamic> json, {
    String fallback = 'Bir hata oluştu',
  }) {
    final candidates = [
      json['error_message'],
      json['message'],
      json['success_message'],
      json['detail'],
      json['error'],
    ];
    for (final value in candidates) {
      if (value == null) continue;
      if (value is String && value.trim().isNotEmpty) return value;
      if (value is bool) return value ? 'İşlem başarısız' : fallback;
      if (value is num) return value.toString();
    }
    return fallback;
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => 'AuthException: $message';
}
