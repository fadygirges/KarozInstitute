// ============================================================
// features/auth/presentation/providers/auth_provider.dart
// رقم هاتف فقط - تحقق من صحة الأرقام وكلمة المرور
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/models.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  AuthResponse? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthResponse? get currentUser    => _currentUser;
  bool get isLoading               => _isLoading;
  String? get error                => _error;
  bool get isLoggedIn              => _currentUser != null;
  bool get isSuperAdmin            => _currentUser?.role == 'SuperAdmin';
  bool get isAdmin                 => _currentUser?.isAdmin ?? false;
  bool get isStudent               => _currentUser?.role == 'Student';
  bool get isPending               => _currentUser?.role == 'Pending';
  int? get studentId               => _currentUser?.studentId;
  List<int> get adminLevelIds      => _currentUser?.adminLevelIds ?? [];

  // ─── تحقق من رقم الهاتف المصري ────────────────────────
  static String? validatePhone(String phone) {
    final cleaned = phone.trim().replaceAll(' ', '').replaceAll('-', '');
    if (cleaned.isEmpty) return null; // سيتحقق منه الـ validator
    if (cleaned.length != 11) {
      return 'رقم الهاتف يجب أن يكون 11 رقماً';
    }
    if (!cleaned.startsWith('010') &&
        !cleaned.startsWith('011') &&
        !cleaned.startsWith('012') &&
        !cleaned.startsWith('015')) {
      return 'رقم الهاتف يجب أن يبدأ بـ 010 أو 011 أو 012 أو 015';
    }
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'رقم الهاتف يجب أن يحتوي على أرقام فقط';
    }
    return null;
  }

  // ─── تحقق من قوة كلمة المرور ──────────────────────────
  static String? validatePassword(String password) {
    if (password.isEmpty) return null;
    if (password.length < 8) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
    }
    if (!password.contains(RegExp(r'[a-zA-Z]'))) {
      return 'كلمة المرور يجب أن تحتوي على حروف إنجليزية';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'كلمة المرور يجب أن تحتوي على أرقام';
    }
    return null;
  }

  // ─── تسجيل دخول ──────────────────────────────────────
  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post(
        ApiConstants.login,
        data: {'phone': phone.trim(), 'password': password},
      );

      final auth = AuthResponse.fromJson(response.data);
      _currentUser = auth;
      await _api.saveToken(auth.token);
      await _saveUserData(auth);

      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── تسجيل جديد (ينتظر موافقة) ───────────────────────
  Future<bool> register({
    required String fullName,
    required String phone,
    required String password,
    String? studentCode,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post(
        ApiConstants.register,
        data: {
          'fullName':    fullName.trim(),
          'phone':       phone.trim(),
          'password':    password,
          'studentCode': studentCode?.trim(),
        },
      );

      final auth = AuthResponse.fromJson(response.data);
      _currentUser = auth;
      await _api.saveToken(auth.token);
      await _saveUserData(auth);

      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── تسجيل الخروج ────────────────────────────────────
  Future<void> logout() async {
    _currentUser = null;
    await _api.clearToken();
    await _clearUserData();
    notifyListeners();
  }

  // ─── استعادة الجلسة ──────────────────────────────────
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token    = prefs.getString('jwt_token');
    final fullName = prefs.getString('user_name');
    final phone    = prefs.getString('user_phone');
    final role     = prefs.getString('user_role');
    final sid      = prefs.getString('student_id');
    final levels   = prefs.getStringList('admin_levels') ?? [];

    if (token == null || phone == null) return false;

    _currentUser = AuthResponse(
      token:         token,
      fullName:      fullName ?? '',
      phone:         phone,
      role:          role ?? 'Student',
      studentId:     sid != null ? int.tryParse(sid) : null,
      adminLevelIds: levels.map((e) => int.tryParse(e) ?? 0)
          .where((e) => e > 0)
          .toList(),
    );
    notifyListeners();
    return true;
  }

  Future<void> _saveUserData(AuthResponse auth) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', auth.token);
    await prefs.setString('user_name', auth.fullName);
    await prefs.setString('user_phone', auth.phone);
    await prefs.setString('user_role', auth.role);
    if (auth.studentId != null) {
      await prefs.setString('student_id', auth.studentId.toString());
    }
    if (auth.adminLevelIds.isNotEmpty) {
      await prefs.setStringList(
          'admin_levels', auth.adminLevelIds.map((e) => e.toString()).toList());
    }
  }

  Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
