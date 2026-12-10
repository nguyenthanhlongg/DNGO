import 'package:dio/dio.dart';
import '../utils/app_logger.dart';
import 'local_storage_service.dart';
import 'auth/auth_service.dart';
import 'auth/auth_session.dart';

/// Interceptor để xử lý request/response và thêm token vào header
class NetworkInterceptor extends Interceptor {
  final LocalStorageService _localStorageService;
  final AuthService _authService = AuthService();

  NetworkInterceptor(this._localStorageService);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add authorization token if exists
    final token = await _localStorageService.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Add content type
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    // Log request
    AppLogger.logRequest(
      options.method,
      options.uri.toString(),
      data: options.data,
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Log response
    AppLogger.logResponse(
      response.statusCode ?? 0,
      response.requestOptions.uri.toString(),
      data: response.data,
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Log error
    AppLogger.logApiError(
      err.requestOptions.method,
      err.requestOptions.uri.toString(),
      err.message,
    );

    // Handle 401 Unauthorized - Token expired
    if (err.response?.statusCode == 401 &&
        err.requestOptions.headers['Authorization'] is String) {
      // Try to refresh token
      final refreshed = await _refreshToken(err.requestOptions);
      if (refreshed) {
        // Retry original request
        try {
          final response = await Dio().fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          // If retry fails, continue with error
        }
      } else if (await readSessionToken() == null &&
          await _localStorageService.getRefreshToken() == null) {
        await _authService.handleUnauthorized();
      }
    }

    handler.next(err);
  }

  Future<bool> _refreshToken(RequestOptions options) async {
    final authorization = options.headers['Authorization'] as String;
    if (!authorization.startsWith('Bearer ')) return false;
    final token = await readSessionToken(
      rejectedToken: authorization.substring(7),
    );
    if (token == null) return false;
    options.headers['Authorization'] = 'Bearer $token';
    return true;
  }
}
