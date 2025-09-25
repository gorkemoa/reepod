import 'package:flutter/material.dart';
import '../models/register_response.dart';
import '../models/login_response.dart';
import '../services/cache_service.dart';
import '../services/auth_service.dart';
import '../utils/logger_util.dart';

class AuthViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  RegisterResponse? _lastResponse;
  LoginResponse? _lastLoginResponse;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RegisterResponse? get lastResponse => _lastResponse;
  LoginResponse? get lastLoginResponse => _lastLoginResponse;

  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  void _setError(String? message) {
    if (_errorMessage != message) {
      _errorMessage = message;
      notifyListeners();
    }
  }

  void clearState() {
    _isLoading = false;
    _errorMessage = null;
    _lastResponse = null;
    _lastLoginResponse = null;
    notifyListeners();
  }

  Future<RegisterResponse?> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required bool policy,
    required bool kvkk,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final res = await AuthService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        policy: policy,
        kvkk: kvkk,
      );

      LoggerUtil.debug('Register yanıtı alındı');

      final parsed = RegisterResponse.fromJson(res);
      _lastResponse = parsed;
      // Kayıt sonrası token varsa sakla
      if (parsed.data.userToken != null && parsed.data.userToken!.isNotEmpty) {
        await CacheService.saveAuthToken(parsed.data.userToken!);
      }
      notifyListeners();
      return parsed;
    } on AuthException catch (e) {
      LoggerUtil.error('Register hata: ${e.message}');
      _setError(e.message);
      return null;
    } catch (e, st) {
      LoggerUtil.error('Register beklenmedik hata', e, st);
      _setError('Beklenmedik hata: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<LoginResponse?> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final res = await AuthService.login(email: email, password: password);

      LoggerUtil.debug('Login yanıtı alındı');

      final parsed = LoginResponse.fromJson(res);
      _lastLoginResponse = parsed;
      // Login sonrası token'ı sakla
      if (parsed.data.token != null && parsed.data.token!.isNotEmpty) {
        await CacheService.saveAuthToken(parsed.data.token!);
      }
      notifyListeners();
      return parsed;
    } on AuthException catch (e) {
      LoggerUtil.error('Login hata: ${e.message}');
      _setError(e.message);
      return null;
    } catch (e, st) {
      LoggerUtil.error('Login beklenmedik hata', e, st);
      _setError('Beklenmedik hata: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }
}
