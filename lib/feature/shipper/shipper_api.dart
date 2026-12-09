import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../core/services/auth/simple_auth_helper.dart';

class ShipperApi {
  Future<Object?> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
  }) async {
    final token = await getToken();
    if (token == null) {
      throw const ShipperException('Vui lòng đăng nhập lại.', 401);
    }
    final request =
        http.Request(method, Uri.parse('${AppConfig.baseUrl}/shipper/$path'))
          ..headers.addAll({
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          });
    if (body != null) request.body = jsonEncode(body);
    final client = http.Client();
    try {
      final response = await (() async => http.Response.fromStream(
        await client.send(request),
      ))().timeout(const Duration(seconds: 15));
      final payload = jsonDecode(utf8.decode(response.bodyBytes));
      if (payload is! Map<String, dynamic> ||
          response.statusCode >= 300 ||
          payload['success'] != true) {
        final message = payload is Map ? payload['message'] : null;
        throw ShipperException(
          message is String
              ? message
              : 'Máy chủ không trả về dữ liệu giao hàng.',
          response.statusCode,
        );
      }
      return payload['data'];
    } finally {
      client.close();
    }
  }
}

class ShipperException implements Exception {
  const ShipperException(this.message, this.code);
  final String message;
  final int code;
}
