// ============================================================
// core/utils/api_service.dart - Web Compatible
// بدون flutter_secure_storage
// ============================================================

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiService {
  late final Dio _dio;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl:        ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept':       'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwt_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('jwt_token');
        }
        return handler.next(error);
      },
    ));
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? queryParams}) async =>
      _dio.get(path, queryParameters: queryParams);

  /// يحمّل ملفاً ثنائياً (مثل تقرير الإكسيل) مع إرسال التوكن تلقائياً
  Future<List<int>> getBytes(String path,
      {Map<String, dynamic>? queryParams}) async {
    final response = await _dio.get<List<int>>(
      path,
      queryParameters: queryParams,
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data ?? <int>[];
  }

  Future<Response> post(String path, {dynamic data}) async =>
      _dio.post(path, data: data);

  Future<Response> put(String path, {dynamic data}) async =>
      _dio.put(path, data: data);

  Future<Response> delete(String path) async =>
      _dio.delete(path);

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

// ─── ApiException ───────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  final int?   statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => message;

  /// ✅ يُحدَّث من LanguageProvider عند كل تبديل لغة، حتى تكون رسائل
  /// الأخطاء هنا (خارج شجرة الـ widgets) ثنائية اللغة أيضاً.
  static String currentLang = 'ar';

  factory ApiException.fromDio(DioException e) {
    final isAr = currentLang == 'ar';

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return ApiException(message: isAr ? 'انتهت مهلة الاتصال' : 'Connection timed out');
    }
    if (e.type == DioExceptionType.connectionError) {
      return ApiException(
          message: isAr
              ? 'تعذر الاتصال - تأكد من تشغيل API على http://localhost:5000'
              : 'Could not connect - make sure the API is running on http://localhost:5000');
    }
    final code = e.response?.statusCode;
    final serverMsg = e.response?.data is Map
        ? (e.response?.data as Map)['message'] as String?
        : null;

    switch (code) {
      case 400: return ApiException(message: serverMsg ?? (isAr ? 'بيانات غير صحيحة' : 'Invalid data'), statusCode: 400);
      case 401: return ApiException(message: isAr ? 'غير مصرح لك بالدخول' : 'Unauthorized', statusCode: 401);
      case 403: return ApiException(message: isAr ? 'ليس لديك صلاحية' : 'You do not have permission', statusCode: 403);
      case 404: return ApiException(message: serverMsg ?? (isAr ? 'البيانات غير موجودة' : 'Data not found'), statusCode: 404);
      case 500: return ApiException(message: isAr ? 'خطأ في الخادم' : 'Server error', statusCode: 500);
      default:  return ApiException(message: serverMsg ?? (isAr ? 'حدث خطأ غير متوقع' : 'An unexpected error occurred'));
    }
  }
}
