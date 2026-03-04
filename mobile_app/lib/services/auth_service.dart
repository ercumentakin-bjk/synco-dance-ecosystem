import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'api_client.dart';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _tokenKey = 'auth_token';
  final String _refreshTokenKey = 'refresh_token';

  // Getter for token, useful for synchronous checks, but remember storage is async
  String? _cachedToken;

  Future<void> login(String email, String password) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/login',
        data: {
          'username': email, // OAuth2PasswordRequestForm expects 'username' instead of email
          'password': password,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      final data = response.data;
      if (data['access_token'] != null) {
        await saveTokens(data['access_token'], data['refresh_token']);
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Geçersiz email veya şifre');
    }
  }

  Future<void> register(String email, String password, String fullName, String slug) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
          'slug': slug,
        },
      );

      final data = response.data;
      if (data['access_token'] != null) {
        await saveTokens(data['access_token'], data['refresh_token']);
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Kayıt olurken bir hata oluştu');
    }
  }

  Future<void> saveTokens(String token, String? refreshToken) async {
    _cachedToken = token;
    await _storage.write(key: _tokenKey, value: token);
    if (refreshToken != null) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
  }

  Future<void> logout() async {
    _cachedToken = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;
    _cachedToken = await _storage.read(key: _tokenKey);
    return _cachedToken;
  }
}
