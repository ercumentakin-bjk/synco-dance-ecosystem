import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static Future<Response> get(String endpoint) async {
    final urlString = '${ApiConfig.baseUrl}$endpoint';
    debugPrint('API_REQUEST_START => GET: $urlString');
    try {
      final response = await dio.get(endpoint);
      debugPrint('API_REQUEST_COMPLETED => GET: $urlString [${response.statusCode}]');
      if (response.statusCode != 200) {
        debugPrint('API_ERROR_BODY => ${response.data}');
      }
      return response;
    } catch (e) {
      debugPrint('API_REQUEST_FAILED => GET: $urlString ERROR: $e');
      rethrow;
    }
  }

  static Future<Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    final urlString = '${ApiConfig.baseUrl}$endpoint';
    debugPrint('API_REQUEST_RUNTIME => URL: $urlString');
    return dio.post(
      endpoint,
      data: body,
    );
  }

  static String fixImageUrl(String url) {
    if (url.isEmpty || url == 'null') return '${ApiConfig.baseUrl}/uploads/placeholder.jpg';
    String fixedUrl = url;
    
    // Specifically target the exact backend upload path to avoid resolving issues
    if (fixedUrl.contains('i.pravatar.cc')) {
      fixedUrl = '${ApiConfig.baseUrl}/uploads/massimo_lusso_portrait_1.jpg';
    } else if (!fixedUrl.startsWith('http')) {
      fixedUrl = '${ApiConfig.baseUrl}/uploads/$fixedUrl';
    } else if (fixedUrl.contains('localhost')) {
      fixedUrl = fixedUrl.replaceFirst('localhost', '192.168.1.37');
    }

    // Force API base URL resolution to prevent HTTP request failed (status: 0) for external links that error out
    if (!fixedUrl.startsWith('http://192.168.1.37:3000') && !fixedUrl.startsWith('https://')) {
       fixedUrl = 'http://192.168.1.37:3000/uploads/' + fixedUrl.split('/').last;
    }

    // Proactively convert https to http for our local backend to avoid cert issues if configured
    if (fixedUrl.contains('192.168.1.37:3000') && fixedUrl.startsWith('https://')) {
      fixedUrl = fixedUrl.replaceFirst('https://', 'http://');
    }

    return fixedUrl;
  }
}
