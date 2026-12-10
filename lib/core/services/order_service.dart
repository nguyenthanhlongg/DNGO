import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/buyer_order_model.dart';
import 'auth/simple_auth_helper.dart';
export '../models/buyer_order_model.dart';

/// Service để fetch danh sách đơn hàng từ API
class OrderService {
  static const String _baseUrl = AppConfig.baseUrl;

  /// Huỷ đơn hàng
  Future<CancelOrderResponse> cancelOrder(String maDonHang, {String reason = ''}) async {
    debugPrint('📦 [ORDER SERVICE] Cancelling order: $maDonHang');

    try {
      final token = await getToken();

      if (token == null) {
        throw Exception('User not logged in');
      }

      final url = Uri.parse('$_baseUrl/orders/$maDonHang');

      debugPrint('📦 [ORDER SERVICE] DELETE Request URL: $url');

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'reason': reason}),
      );

      debugPrint('📦 [ORDER SERVICE] Response status: ${response.statusCode}');
      debugPrint('📦 [ORDER SERVICE] Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        final result = CancelOrderResponse.fromJson(jsonData);
        if (!result.success) throw Exception(result.message);
        return result;
      } else {
        final errorData = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(errorData['message'] ?? 'Không thể huỷ đơn hàng');
      }
    } catch (e) {
      debugPrint('❌ [ORDER SERVICE] Cancel order error: $e');
      rethrow;
    }
  }

  /// Fetch chi tiết đơn hàng
  Future<OrderDetailResponse> getOrderDetail(String maDonHang) async {
    debugPrint('📦 [ORDER SERVICE] Fetching order detail: $maDonHang');

    try {
      final token = await getToken();

      if (token == null) {
        throw Exception('User not logged in');
      }

      final url = Uri.parse('$_baseUrl/orders/$maDonHang');

      debugPrint('📦 [ORDER SERVICE] Request URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📦 [ORDER SERVICE] Response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        return OrderDetailResponse.fromJson(jsonData);
      } else {
        throw Exception(
            'Failed to fetch order detail: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ [ORDER SERVICE] Error: $e');
      rethrow;
    }
  }

  /// Fetch danh sách đơn hàng
  Future<OrderListResponse> getOrders({
    int page = 1,
    int limit = 12,
  }) async {
    debugPrint('📦 [ORDER SERVICE] Fetching orders (page $page, limit $limit)');

    try {
      final token = await getToken();

      if (token == null) {
        throw Exception('User not logged in');
      }

      final buyerId = await getUserId();
      if (buyerId == null) {
        throw Exception('Buyer ID not found');
      }

      // API yêu cầu buyer_id và trailing slash giống cart API
      final url = Uri.parse('$_baseUrl/orders/').replace(
        queryParameters: {
          'buyer_id': buyerId,
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      debugPrint('📦 [ORDER SERVICE] Request URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📦 [ORDER SERVICE] Response status: ${response.statusCode}');
      debugPrint('📦 [ORDER SERVICE] Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        return OrderListResponse.fromJson(jsonData);
      } else {
        throw Exception(
            'Failed to fetch orders: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ [ORDER SERVICE] Error: $e');
      rethrow;
    }
  }
}
