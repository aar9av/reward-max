import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../config/app_config.dart';
import '../../models/reward_max_models.dart';

/// Stateless HTTP client that attaches the current Firebase JWT token
/// in `Authorization: Bearer <token>` on every request.
class ApiClient {
  late final Dio dio;

  ApiClient(FirebaseAuth? firebaseAuth) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        // Allow enough headroom for Render free-tier ~50s cold starts
        receiveTimeout: const Duration(seconds: 80),
        headers: const {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final user = firebaseAuth?.currentUser;
          if (user != null) {
            final token = await user.getIdToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 &&
              error.requestOptions.extra['retried'] != true) {
            final user = firebaseAuth?.currentUser;
            if (user != null) {
              final refreshed = await user.getIdToken(true);
              if (refreshed != null && refreshed.isNotEmpty) {
                final opts = error.requestOptions;
                opts.headers['Authorization'] = 'Bearer $refreshed';
                opts.extra['retried'] = true;
                try {
                  final response = await dio.fetch<dynamic>(opts);
                  return handler.resolve(response);
                } catch (_) {
                  // Fall through to standard error handling
                }
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static ApiException mapDioError(DioException ex) {
    final status = ex.response?.statusCode;
    final data = ex.response?.data;

    if (ex.type == DioExceptionType.connectionError ||
        ex.type == DioExceptionType.connectionTimeout ||
        ex.type == DioExceptionType.receiveTimeout ||
        ex.type == DioExceptionType.sendTimeout) {
      return ApiException(
        'Unable to connect to Reward Max servers. Please try again shortly.',
        statusCode: status,
        kind: ApiErrorKind.serverUnavailable,
      );
    }

    if (status != null && status >= 500) {
      return ApiException(
        'Our service is temporarily unavailable. Please try again in a moment.',
        statusCode: status,
        kind: ApiErrorKind.serverUnavailable,
      );
    }

    if (status == 401 || status == 403) {
      return ApiException(
        'Your session expired. Please sign in again.',
        statusCode: status,
        kind: ApiErrorKind.unauthorized,
      );
    }

    if (status == 429) {
      return const ApiException(
        'Too many requests. Please wait a minute before trying again.',
        statusCode: 429,
        kind: ApiErrorKind.rateLimited,
      );
    }

    if (data is Map<String, dynamic> && data['error'] is String) {
      return ApiException(
        data['error'] as String,
        statusCode: status,
        kind: status == 409 ? ApiErrorKind.conflict : ApiErrorKind.badRequest,
      );
    }

    return ApiException(
      'Unable to complete your request right now. Please try again.',
      statusCode: status,
      kind: ApiErrorKind.unknown,
    );
  }
}
