// ============================================================
// core/models/models.dart - محدّث كاملاً
// بدون email/age - رقم هاتف فقط
// ============================================================

// ─── Auth ──────────────────────────────────────────────────
class AuthResponse {
  final String token;
  final String fullName;
  final String phone;
  final String role;
  final int? studentId;
  final List<int> adminLevelIds;

  AuthResponse({
    required this.token,
    required this.fullName,
    required this.phone,
    required this.role,
    this.studentId,
    this.adminLevelIds = const [],
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    token:         json['token'] ?? '',
    fullName:      json['fullName'] ?? '',
    phone:         json['phone'] ?? '',
    role:          json['role'] ?? 'Pending',
    studentId:     json['studentId'],
    adminLevelIds: (json['adminLevelIds'] as List<dynamic>? ?? [])
        .map((e) => e as int)
        .toList(),
  );

  bool get isSuperAdmin => role == 'SuperAdmin';
  bool get isAdmin      => role == 'Admin' || role == 'SuperAdmin';
  bool get isStudent    => role == 'Student';
  bool get isPending    => role == 'Pending';
}

// ─── Student ───────────────────────────────────────────────
class StudentModel {
  final int id;
  final int userId;
  final String fullName;
  final String phone;
  final String? studentCode;
  final int levelId;
  final String levelName;
  final int termId;
  final int termNumber;
  final DateTime enrollmentDate;
  final String status;
  final bool isPending;

  StudentModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.phone,
    this.studentCode,
    required this.levelId,
    required this.levelName,
    required this.termId,
    required this.termNumber,
    required this.enrollmentDate,
    required this.status,
    this.isPending = false,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) => StudentModel(
    id:             json['id'] ?? 0,
    userId:         json['userId'] ?? 0,
    fullName:       json['fullName'] ?? '',
    phone:          json['phone'] ?? '',
    studentCode:    json['studentCode'],
    levelId:        json['levelId'] ?? 0,
    levelName:      json['levelName'] ?? '',
    termId:         json['termId'] ?? 0,
    termNumber:     json['termNumber'] ?? 0,
    enrollmentDate: DateTime.tryParse(json['enrollmentDate'] ?? '') ?? DateTime.now(),
    status:         json['status'] ?? 'Active',
    isPending:      json['isPending'] ?? false,
  );

  String statusLabel(String lang) {
    if (lang == 'ar') {
      switch (status) {
        case 'Active':    return 'نشط';
        case 'Pending':   return 'منتظر';
        case 'Repeated':  return 'إعادة';
        case 'Graduated': return 'خريج';
        case 'Failed':    return 'راسب';
        default:          return status;
      }
    } else {
      switch (status) {
        case 'Active':    return 'Active';
        case 'Pending':   return 'Pending';
        case 'Repeated':  return 'Repeated';
        case 'Graduated': return 'Graduated';
        case 'Failed':    return 'Failed';
        default:          return status;
      }
    }
  }
}

// ─── Pending User ──────────────────────────────────────────
class PendingUserModel {
  final int userId;
  final String fullName;
  final String phone;
  final String? studentCode;
  final DateTime createdAt;

  PendingUserModel({
    required this.userId,
    required this.fullName,
    required this.phone,
    this.studentCode,
    required this.createdAt,
  });

  factory PendingUserModel.fromJson(Map<String, dynamic> json) => PendingUserModel(
    userId:      json['userId'] ?? 0,
    fullName:    json['fullName'] ?? '',
    phone:       json['phone'] ?? '',
    studentCode: json['studentCode'],
    createdAt:   DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );
}

// ─── Admin ─────────────────────────────────────────────────
class AdminModel {
  final int userId;
  final String fullName;
  final String phone;
  final List<String> levelNames;
  final List<int> levelIds;
  final DateTime createdAt;

  AdminModel({
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.levelNames,
    required this.levelIds,
    required this.createdAt,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) => AdminModel(
    userId:     json['userId'] ?? 0,
    fullName:   json['fullName'] ?? '',
    phone:      json['phone'] ?? '',
    levelNames: (json['levelNames'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList(),
    levelIds:   (json['levelIds'] as List<dynamic>? ?? [])
        .map((e) => e as int)
        .toList(),
    createdAt:  DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );
}

// ─── Level ─────────────────────────────────────────────────
class LevelModel {
  final int id;
  final String name;
  final int orderNumber;
  final List<TermModel> terms;

  LevelModel({
    required this.id,
    required this.name,
    required this.orderNumber,
    required this.terms,
  });

  factory LevelModel.fromJson(Map<String, dynamic> json) => LevelModel(
    id:          json['id'] ?? 0,
    name:        json['name'] ?? '',
    orderNumber: json['orderNumber'] ?? 0,
    terms:       (json['terms'] as List<dynamic>? ?? [])
        .map((t) => TermModel.fromJson(t))
        .toList(),
  );
}

// ─── Term ──────────────────────────────────────────────────
class TermModel {
  final int id;
  final int levelId;
  final String levelName;
  final int termNumber;
  final List<SubjectModel> subjects;

  TermModel({
    required this.id,
    required this.levelId,
    required this.levelName,
    required this.termNumber,
    this.subjects = const [],
  });

  factory TermModel.fromJson(Map<String, dynamic> json) => TermModel(
    id:         json['id'] ?? 0,
    levelId:    json['levelId'] ?? 0,
    levelName:  json['levelName'] ?? '',
    termNumber: json['termNumber'] ?? 0,
    subjects:   (json['subjects'] as List<dynamic>? ?? [])
        .map((s) => SubjectModel.fromJson(s))
        .toList(),
  );

  String termName(String lang) =>
      termNumber == 1
          ? (lang == 'ar' ? 'الترم الأول' : 'First Term')
          : (lang == 'ar' ? 'الترم الثاني' : 'Second Term');
}

// ─── Subject ───────────────────────────────────────────────
class SubjectModel {
  final int id;
  final String name;
  final int levelId;
  final String levelName;
  final int termId;
  final int termNumber;

  SubjectModel({
    required this.id,
    required this.name,
    required this.levelId,
    required this.levelName,
    required this.termId,
    required this.termNumber,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
    id:         json['id'] ?? 0,
    name:       json['name'] ?? '',
    levelId:    json['levelId'] ?? 0,
    levelName:  json['levelName'] ?? '',
    termId:     json['termId'] ?? 0,
    termNumber: json['termNumber'] ?? 0,
  );
}

// ─── Quiz ──────────────────────────────────────────────────
class QuizModel {
  final int id;
  final String title;
  final String subjectName;
  final String levelName;
  final int levelId;
  final int termId;
  final int termNumber;
  final double totalMark;
  final DateTime createdAt;
  final DateTime startAt;
  final DateTime endAt;

  /// NotStarted | Active | Closed - يُحسب من السيرفر
  final String timeStatus;

  final int submissionsCount;
  final int pendingGradingCount;
  final List<QuestionModel> questions;

  QuizModel({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.levelName,
    required this.levelId,
    required this.termId,
    required this.termNumber,
    required this.totalMark,
    required this.createdAt,
    required this.startAt,
    required this.endAt,
    this.timeStatus = 'NotStarted',
    this.submissionsCount = 0,
    this.pendingGradingCount = 0,
    required this.questions,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) => QuizModel(
    id:          json['id'] ?? 0,
    title:       json['title'] ?? '',
    subjectName: json['subjectName'] ?? '',
    levelName:   json['levelName'] ?? '',
    levelId:     json['levelId'] ?? 0,
    termId:      json['termId'] ?? 0,
    termNumber:  json['termNumber'] ?? 0,
    totalMark:   (json['totalMark'] ?? 0).toDouble(),
    createdAt:   DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    startAt:     DateTime.tryParse(json['startAt'] ?? '') ?? DateTime.now(),
    endAt:       DateTime.tryParse(json['endAt'] ?? '') ?? DateTime.now(),
    timeStatus:  json['timeStatus'] ?? 'NotStarted',
    submissionsCount:    json['submissionsCount'] ?? 0,
    pendingGradingCount: json['pendingGradingCount'] ?? 0,
    questions:   (json['questions'] as List<dynamic>? ?? [])
        .map((q) => QuestionModel.fromJson(q))
        .toList(),
  );

  bool get isNotStarted => timeStatus == 'NotStarted';
  bool get isActive => timeStatus == 'Active';
  bool get isClosed => timeStatus == 'Closed';

  /// الوقت المتبقي للانتهاء (يُستخدم لعداد التنازلي محلياً على الجهاز)
  Duration get remainingTime {
    final remaining = endAt.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }
}

// ─── Quiz Submission Summary (for admin grading list) ───────
class QuizSubmissionSummaryModel {
  final int studentId;
  final String studentName;
  final double totalScore;
  final double maxScore;
  final bool isGraded;
  final bool hasEssay;
  final DateTime submittedAt;

  QuizSubmissionSummaryModel({
    required this.studentId,
    required this.studentName,
    required this.totalScore,
    required this.maxScore,
    required this.isGraded,
    required this.hasEssay,
    required this.submittedAt,
  });

  factory QuizSubmissionSummaryModel.fromJson(Map<String, dynamic> json) =>
      QuizSubmissionSummaryModel(
        studentId:   json['studentId'] ?? 0,
        studentName: json['studentName'] ?? '',
        totalScore:  (json['totalScore'] ?? 0).toDouble(),
        maxScore:    (json['maxScore'] ?? 0).toDouble(),
        isGraded:    json['isGraded'] ?? false,
        hasEssay:    json['hasEssay'] ?? false,
        submittedAt: DateTime.tryParse(json['submittedAt'] ?? '') ?? DateTime.now(),
      );
}

class QuestionModel {
  final int id;
  final String questionText;
  final String questionType;
  final double marks;
  final List<OptionModel> options;

  QuestionModel({
    required this.id,
    required this.questionText,
    required this.questionType,
    required this.marks,
    required this.options,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) => QuestionModel(
    id:           json['id'] ?? 0,
    questionText: json['questionText'] ?? '',
    questionType: json['questionType'] ?? '',
    marks:        (json['marks'] ?? 0).toDouble(),
    options:      (json['options'] as List<dynamic>? ?? [])
        .map((o) => OptionModel.fromJson(o))
        .toList(),
  );

  String typeLabel(String lang) {
    if (lang == 'ar') {
      switch (questionType) {
        case 'MultipleChoice': return 'اختيار من متعدد';
        case 'TrueFalse':      return 'صح وخطأ';
        case 'Essay':          return 'مقالي';
        default:               return questionType;
      }
    } else {
      switch (questionType) {
        case 'MultipleChoice': return 'Multiple Choice';
        case 'TrueFalse':      return 'True / False';
        case 'Essay':          return 'Essay';
        default:               return questionType;
      }
    }
  }
}

class OptionModel {
  final int id;
  final String optionText;
  final bool isCorrect;

  OptionModel({required this.id, required this.optionText, required this.isCorrect});

  factory OptionModel.fromJson(Map<String, dynamic> json) => OptionModel(
    id:         json['id'] ?? 0,
    optionText: json['optionText'] ?? '',
    isCorrect:  json['isCorrect'] ?? false,
  );
}

// ─── Results ───────────────────────────────────────────────
class TermResultModel {
  final int studentId;
  final String studentName;
  final int termId;
  final int termNumber;
  final int levelId;
  final String levelName;
  final double totalScore;
  final String status;
  final List<QuizScoreModel> quizScores;

  TermResultModel({
    required this.studentId,
    required this.studentName,
    required this.termId,
    required this.termNumber,
    required this.levelId,
    required this.levelName,
    required this.totalScore,
    required this.status,
    required this.quizScores,
  });

  factory TermResultModel.fromJson(Map<String, dynamic> json) => TermResultModel(
    studentId:   json['studentId'] ?? 0,
    studentName: json['studentName'] ?? '',
    termId:      json['termId'] ?? 0,
    termNumber:  json['termNumber'] ?? 0,
    levelId:     json['levelId'] ?? 0,
    levelName:   json['levelName'] ?? '',
    totalScore:  (json['totalScore'] ?? 0).toDouble(),
    status:      json['status'] ?? 'Pending',
    quizScores:  (json['quizScores'] as List<dynamic>? ?? [])
        .map((q) => QuizScoreModel.fromJson(q))
        .toList(),
  );
}

class QuizScoreModel {
  final int quizId;
  final String quizTitle;
  final String subjectName;
  final double score;
  final double maxScore;

  QuizScoreModel({
    required this.quizId,
    required this.quizTitle,
    required this.subjectName,
    required this.score,
    required this.maxScore,
  });

  factory QuizScoreModel.fromJson(Map<String, dynamic> json) => QuizScoreModel(
    quizId:      json['quizId'] ?? 0,
    quizTitle:   json['quizTitle'] ?? '',
    subjectName: json['subjectName'] ?? '',
    score:       (json['score'] ?? 0).toDouble(),
    maxScore:    (json['maxScore'] ?? 0).toDouble(),
  );
}

class YearResultModel {
  final int studentId;
  final String studentName;
  final String levelName;
  final double term1Score;
  final double term2Score;
  final double finalScore;
  final String finalDecision;

  YearResultModel({
    required this.studentId,
    required this.studentName,
    required this.levelName,
    required this.term1Score,
    required this.term2Score,
    required this.finalScore,
    required this.finalDecision,
  });

  factory YearResultModel.fromJson(Map<String, dynamic> json) => YearResultModel(
    studentId:     json['studentId'] ?? 0,
    studentName:   json['studentName'] ?? '',
    levelName:     json['levelName'] ?? '',
    term1Score:    (json['term1Score'] ?? 0).toDouble(),
    term2Score:    (json['term2Score'] ?? 0).toDouble(),
    finalScore:    (json['finalScore'] ?? 0).toDouble(),
    finalDecision: json['finalDecision'] ?? 'Pending',
  );
}

class GraduateModel {
  final int id;
  final int studentId;
  final String studentName;
  final String phone;
  final DateTime graduationDate;

  GraduateModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.phone,
    required this.graduationDate,
  });

  factory GraduateModel.fromJson(Map<String, dynamic> json) => GraduateModel(
    id:             json['id'] ?? 0,
    studentId:      json['studentId'] ?? 0,
    studentName:    json['studentName'] ?? '',
    phone:          json['phone'] ?? '',
    graduationDate: DateTime.tryParse(json['graduationDate'] ?? '') ?? DateTime.now(),
  );
}

class DashboardModel {
  final int totalStudents;
  final int totalQuizzes;
  final int totalGraduates;
  final int pendingUsers;
  final int totalAdmins;
  final List<LevelDistributionModel> levelDistribution;

  DashboardModel({
    required this.totalStudents,
    required this.totalQuizzes,
    required this.totalGraduates,
    required this.pendingUsers,
    required this.totalAdmins,
    required this.levelDistribution,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
    totalStudents:     json['totalStudents'] ?? 0,
    totalQuizzes:      json['totalQuizzes'] ?? 0,
    totalGraduates:    json['totalGraduates'] ?? 0,
    pendingUsers:      json['pendingUsers'] ?? 0,
    totalAdmins:       json['totalAdmins'] ?? 0,
    levelDistribution: (json['levelDistribution'] as List<dynamic>? ?? [])
        .map((l) => LevelDistributionModel.fromJson(l))
        .toList(),
  );
}

class LevelDistributionModel {
  final String levelName;
  final int term1Count;
  final int term2Count;
  final int totalCount;

  LevelDistributionModel({
    required this.levelName,
    required this.term1Count,
    required this.term2Count,
    required this.totalCount,
  });

  factory LevelDistributionModel.fromJson(Map<String, dynamic> json) =>
      LevelDistributionModel(
        levelName:  json['levelName'] ?? '',
        term1Count: json['term1Count'] ?? 0,
        term2Count: json['term2Count'] ?? 0,
        totalCount: json['totalCount'] ?? 0,
      );
}
