// ============================================================
// core/providers/providers.dart - نسخة نهائية مصححة
// StudentsProvider + QuizProvider + ResultsProvider
// الفلترة الفعلية تتم في الباك إند (allowedLevelIds يُرسل كـ JWT claims
// ويُقرأ في الكونترولر) - لا حاجة لفلترة محلية وهمية بعد الآن.
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../utils/api_service.dart';
import '../constants/api_constants.dart';
import '../models/models.dart';

// ════════════════════════════════════════════════════════════
// STUDENTS PROVIDER
// ════════════════════════════════════════════════════════════
class StudentsProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<StudentModel> _students = [];
  StudentModel? _selected;
  bool _isLoading = false;
  String? _error;

  List<StudentModel> get students => _students;
  StudentModel? get selected => _selected;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// تحميل الطلاب - الباك إند يفلتر تلقائياً حسب دور المستخدم
  /// (SuperAdmin يرى الكل، Admin يرى مراحله فقط حسب JWT claims)
  Future<void> loadStudents({int? levelId, int? termId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, dynamic>{};
      if (levelId != null) params['levelId'] = levelId;
      if (termId != null) params['termId'] = termId;

      final r = await _api.get(ApiConstants.students, queryParams: params);
      _students = (r.data as List).map((s) => StudentModel.fromJson(s)).toList();
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStudent(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      final r = await _api.get(ApiConstants.studentById(id));
      _selected = StudentModel.fromJson(r.data);
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      await loadStudents();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final r = await _api.get(ApiConstants.studentSearch(query));
      _students = (r.data as List).map((s) => StudentModel.fromJson(s)).toList();
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createStudent({
    required String fullName,
    required String phone,
    required String password,
    String? studentCode,
    required int levelId,
    required int termId,
    required DateTime enrollmentDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _api.post(ApiConstants.students, data: {
        'fullName': fullName,
        'phone': phone,
        'password': password,
        'studentCode': studentCode,
        'levelId': levelId,
        'termId': termId,
        'enrollmentDate': enrollmentDate.toIso8601String(),
      });
      await loadStudents();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStudent(
    int id, {
    required String fullName,
    required String phone,
    required int levelId,
    required int termId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _api.put(ApiConstants.studentById(id), data: {
        'fullName': fullName,
        'phone': phone,
        'levelId': levelId,
        'termId': termId,
      });
      await loadStudents();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteStudent(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _api.delete(ApiConstants.studentById(id));
      _students.removeWhere((s) => s.id == id);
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

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelected() {
    _selected = null;
    notifyListeners();
  }
}

// ════════════════════════════════════════════════════════════
// QUIZ PROVIDER
// ════════════════════════════════════════════════════════════
class QuizProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<QuizModel> _quizzes = [];
  QuizModel? _currentQuiz;
  List<QuizSubmissionSummaryModel> _submissions = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  List<QuizModel> get quizzes => _quizzes;
  QuizModel? get currentQuiz => _currentQuiz;
  List<QuizSubmissionSummaryModel> get submissions => _submissions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  /// تحميل الكويزات - الباك إند يفلتر تلقائياً حسب صلاحية الأدمن
  Future<void> loadQuizzes({int? levelId, int? termId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, dynamic>{};
      if (levelId != null) params['levelId'] = levelId;
      if (termId != null) params['termId'] = termId;

      final r = await _api.get(ApiConstants.quizzes, queryParams: params);
      _quizzes = (r.data as List).map((q) => QuizModel.fromJson(q)).toList();
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadQuiz(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      final r = await _api.get('${ApiConstants.quizzes}/$id');
      _currentQuiz = QuizModel.fromJson(r.data);
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحميل قائمة الطلاب الذين سلّموا كويز معين - لشاشة التصحيح
  Future<void> loadSubmissions(int quizId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _api.get(ApiConstants.quizSubmissions(quizId));
      _submissions = (r.data as List)
          .map((s) => QuizSubmissionSummaryModel.fromJson(s))
          .toList();
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createQuiz({
    required int subjectId,
    required int termId,
    required int levelId,
    required String title,
    required double totalMark,
    required DateTime startAt,
    required DateTime endAt,
    required List<Map<String, dynamic>> questions,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _api.post(ApiConstants.quizzes, data: {
        'subjectId': subjectId,
        'termId': termId,
        'levelId': levelId,
        'title': title,
        'totalMark': totalMark,
        'startAt': startAt.toUtc().toIso8601String(),
        'endAt': endAt.toUtc().toIso8601String(),
        'questions': questions,
      });
      await loadQuizzes();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// تسليم الكويز - لا يعيد النتيجة للطالب (تظهر فقط للأدمن)
  /// يُرجع true عند نجاح التسليم، أو يرمي استثناء عند الفشل (مثل التسليم المزدوج)
  Future<bool> submitQuiz({
    required int quizId,
    required int studentId,
    required List<Map<String, dynamic>> answers,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _api.post(ApiConstants.submitQuiz, data: {
        'quizId': quizId,
        'studentId': studentId,
        'answers': answers,
      });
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

  Future<bool> gradeEssay({
    required int studentId,
    required int questionId,
    required double marksObtained,
  }) async {
    try {
      await _api.put(ApiConstants.gradeEssay, data: {
        'studentId': studentId,
        'questionId': questionId,
        'marksObtained': marksObtained,
      });
      _successMessage = 'تم حفظ الدرجة';
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteQuiz(int id) async {
    try {
      await _api.delete('${ApiConstants.quizzes}/$id');
      _quizzes.removeWhere((q) => q.id == id);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  void clearQuiz() {
    _currentQuiz = null;
    notifyListeners();
  }
}

// ════════════════════════════════════════════════════════════
// RESULTS PROVIDER - النتائج للأدمن فقط
// ════════════════════════════════════════════════════════════
class ResultsProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  TermResultModel? _termResult;
  YearResultModel? _yearResult;
  bool _isLoading = false;
  String? _error;
  String? _message;

  TermResultModel? get termResult => _termResult;
  YearResultModel? get yearResult => _yearResult;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get message => _message;

  Future<void> loadTermResult(int studentId, int termId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _api.get(ApiConstants.termResult(studentId, termId));
      _termResult = TermResultModel.fromJson(r.data);
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadYearResult(int studentId, int levelId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _api.get(ApiConstants.yearResult(studentId, levelId));
      _yearResult = YearResultModel.fromJson(r.data);
    } on DioException catch (e) {
      _error = ApiException.fromDio(e).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> promoteTerm1(int studentId, String decision) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _api.post(ApiConstants.promoteTerm1, data: {
        'studentId': studentId,
        'decision': decision,
      });
      _message = r.data['message'];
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

  Future<bool> promoteTerm2(int studentId, String decision) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _api.post(ApiConstants.promoteTerm2, data: {
        'studentId': studentId,
        'decision': decision,
      });
      _message = r.data['message'];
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

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearMessage() {
    _message = null;
    notifyListeners();
  }
}
