import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api.dart';

class ApiError implements Exception {
  final String message;
  ApiError(this.message);
}

class AuthApi {
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, String> body,
    bool arabic,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/$path'),
          headers: {
            'Content-Type': 'application/json',
            'Accept-Language': arabic ? 'ar' : 'en',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode >= 500) {
      throw ApiError('Server is busy. Please try again in a moment.');
    }
    if (response.statusCode == 429) {
      throw ApiError('Too many requests. Please wait a moment and try again.');
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! Map<String, dynamic>) throw const FormatException();
    // The real server sometimes omits success on a valid response.
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        json['success'] == false) {
      throw ApiError(
        json['message']?.toString() ?? 'Check your details and try again.',
      );
    }
    return json;
  }

  Future<String> verify(String phone, String code, String id, bool ar) async {
    final json = await post('verify', {
      'mobileNumber': phone,
      'otp': code,
      'deviceId': id,
      'devicePlatform': Platform.isIOS ? 'IOS' : 'ANDROID',
    }, ar);
    final token = json['accessToken'];
    if (token is! String || token.isEmpty) throw const FormatException();
    return token;
  }
}
