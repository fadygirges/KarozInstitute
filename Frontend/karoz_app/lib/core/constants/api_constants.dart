// ============================================================
// core/constants/api_constants.dart - محدّث كاملاً
// ============================================================

class ApiConstants {
  static const String baseUrl = 'http://10.95.34.168:5000/api';
  //static const String baseUrl = 'http://10.0.2.2:5000/api';
  // ✅ Flutter Web (Chrome)
 // static const String baseUrl = 'http://localhost:5000/api';

  // ─── Auth ──────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String login    = '/auth/login';

  // ─── Pending ───────────────────────────────────────────
  static const String pendingUsers    = '/pending';
  static const String approvePending  = '/pending/approve';

  // ─── Admins ────────────────────────────────────────────
  static const String admins = '/admins';

  // ─── Students ──────────────────────────────────────────
  static const String students = '/students';
  static String studentById(int id) => '/students/$id';
  static String studentSearch(String q) => '/students/search?query=$q';

  // ─── Levels & Subjects ─────────────────────────────────
  static const String levels   = '/levels';
  static const String subjects = '/subjects';

  // ─── Quizzes ───────────────────────────────────────────
  static const String quizzes    = '/quizzes';
  static const String submitQuiz = '/quizzes/submit';
  static const String gradeEssay = '/quizzes/grade-essay';
  static String quizSubmissions(int quizId) => '/quizzes/$quizId/submissions';

  // ─── Results ───────────────────────────────────────────
  static String termResult(int studentId, int termId) =>
      '/results/term/$studentId/$termId';
  static String yearResult(int studentId, int levelId) =>
      '/results/year/$studentId/$levelId';

  /// تصدير تقرير شامل لكل طلاب مرحلة واحدة (الأدمن: مرحلته فقط)
  static String levelResultsExport(int levelId) =>
      '/results/level/$levelId/export';

  /// تصدير تقرير شامل لكل المراحل معاً في ملف واحد (السوبر أدمن فقط)
  static const String fullInstituteExport = '/results/export-all-levels';

  static const String promoteTerm1 = '/results/promote-term1';
  static const String promoteTerm2 = '/results/promote-term2';

  // ─── Graduates & Dashboard ─────────────────────────────
  static const String graduates = '/graduates';
  static const String dashboard = '/dashboard';
}
