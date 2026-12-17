// ============================================================
// core/providers/language_provider.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_service.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('ar');

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  LanguageProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('app_language') ?? 'ar';
    _locale = Locale(lang);
    ApiException.currentLang = lang;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    ApiException.currentLang = _locale.languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', _locale.languageCode);
    notifyListeners();
  }
}

// ============================================================
// core/constants/app_strings.dart
// قاموس شامل لكل نصوص التطبيق - عربي / إنجليزي
// ============================================================

class AppStrings {
  // ─── App ───────────────────────────────────────────────
  static const Map<String, String> appName = {'ar': 'معهد الكاروز', 'en': 'Karoz Institute'};
  static const Map<String, String> appSubtitle = {'ar': 'للدراسات الكتابية (إعدادي وثانوي)', 'en': 'Biblical Studies (prep and sec)'};
  static const Map<String, String> dedication = {'ar': '＋ مكرسون لخدمة الكلمة ＋', 'en': '＋ Dedicated to the Word ＋'};
  static const Map<String, String> language = {'ar': 'English', 'en': 'العربية'};
  static const Map<String, String> back = {'ar': 'رجوع', 'en': 'Back'};
  static const Map<String, String> cancel = {'ar': 'إلغاء', 'en': 'Cancel'};
  static const Map<String, String> save = {'ar': 'حفظ', 'en': 'Save'};
  static const Map<String, String> delete = {'ar': 'حذف', 'en': 'Delete'};
  static const Map<String, String> edit = {'ar': 'تعديل', 'en': 'Edit'};
  static const Map<String, String> apply = {'ar': 'تطبيق', 'en': 'Apply'};
  static const Map<String, String> clear = {'ar': 'مسح', 'en': 'Clear'};
  static const Map<String, String> confirm = {'ar': 'تأكيد', 'en': 'Confirm'};
  static const Map<String, String> retry = {'ar': 'إعادة المحاولة', 'en': 'Retry'};
  static const Map<String, String> loading = {'ar': 'جاري التحميل...', 'en': 'Loading...'};
  static const Map<String, String> ok = {'ar': 'موافق', 'en': 'OK'};
  static const Map<String, String> error = {'ar': 'خطأ', 'en': 'Error'};
  static const Map<String, String> success = {'ar': 'تم بنجاح', 'en': 'Success'};
  static const Map<String, String> optional = {'ar': 'اختياري', 'en': 'Optional'};
  static const Map<String, String> search = {'ar': 'بحث', 'en': 'Search'};
  static const Map<String, String> filter = {'ar': 'فلترة', 'en': 'Filter'};
  static const Map<String, String> noData = {'ar': 'لا توجد بيانات', 'en': 'No data'};
  static const Map<String, String> loadFailed = {'ar': 'تعذر تحميل البيانات', 'en': 'Failed to load data'};
  static const Map<String, String> connectionError = {'ar': 'تعذر الاتصال بالخادم', 'en': 'Could not connect to the server'};

  // ─── Auth ──────────────────────────────────────────────
  static const Map<String, String> login = {'ar': 'تسجيل الدخول', 'en': 'Login'};
  static const Map<String, String> register = {'ar': 'تسجيل جديد', 'en': 'Register'};
  static const Map<String, String> enterNow = {'ar': 'دخول', 'en': 'Enter'};
  static const Map<String, String> registerNow = {'ar': 'تسجيل', 'en': 'Register'};
  static const Map<String, String> logout = {'ar': 'تسجيل الخروج', 'en': 'Logout'};
  static const Map<String, String> noAccount = {'ar': 'ليس لديك حساب؟ ', 'en': "Don't have an account? "};
  static const Map<String, String> alreadyHaveAccount = {'ar': 'لديك حساب؟ ', 'en': 'Have an account? '};
  static const Map<String, String> registerHere = {'ar': 'سجّل الآن', 'en': 'Register'};
  static const Map<String, String> loginHere = {'ar': 'سجّل الدخول', 'en': 'Login'};
  static const Map<String, String> loginFailed = {'ar': 'فشل تسجيل الدخول', 'en': 'Login failed'};
  static const Map<String, String> registerFailed = {'ar': 'فشل التسجيل', 'en': 'Registration failed'};
  static const Map<String, String> confirmPassword = {'ar': 'تأكيد كلمة المرور', 'en': 'Confirm Password'};
  static const Map<String, String> passwordsDontMatch = {'ar': 'كلمة المرور غير متطابقة', 'en': 'Passwords do not match'};
  static const Map<String, String> phoneOrEmailHint = {'ar': 'رقم الهاتف أو البريد للأدمن', 'en': 'Phone or Email for admin'};
  static const Map<String, String> phoneHintFormat = {'ar': 'يجب أن يبدأ بـ 010 أو 011 أو 012 أو 015', 'en': 'Must start with 010, 011, 012, or 015'};
  static const Map<String, String> passwordHintFormat = {'ar': '8 أحرف على الأقل، حروف وأرقام', 'en': 'Min 8 chars, letters and numbers'};
  static const Map<String, String> noStudyYearNotice = {
    'ar': 'بعد التسجيل، سيقوم الخادم بمراجعة طلبك وتحديد السنة الدراسية لك',
    'en': 'After registration, the servant will review your request and assign your study year',
  };

  // ─── Fields ────────────────────────────────────────────
  static const Map<String, String> fullName = {'ar': 'الاسم الكامل', 'en': 'Full Name'};
  static const Map<String, String> studentCode = {'ar': 'كود الطالب', 'en': 'Student Code'};
  static const Map<String, String> phone = {'ar': 'رقم الهاتف', 'en': 'Phone Number'};
  static const Map<String, String> password = {'ar': 'كلمة المرور', 'en': 'Password'};
  static const Map<String, String> studyYear = {'ar': 'السنة الدراسية', 'en': 'Study Year'};
  static const Map<String, String> studyLevel = {'ar': 'المرحلة الدراسية', 'en': 'Study Level'};
  static const Map<String, String> term = {'ar': 'الترم', 'en': 'Term'};
  static const Map<String, String> firstTerm = {'ar': 'الترم الأول', 'en': 'First Term'};
  static const Map<String, String> secondTerm = {'ar': 'الترم الثاني', 'en': 'Second Term'};
  static const Map<String, String> allLevels = {'ar': 'كل المراحل', 'en': 'All Levels'};
  static const Map<String, String> allTerms = {'ar': 'كل الترمين', 'en': 'All Terms'};
  static const Map<String, String> age = {'ar': 'العمر', 'en': 'Age'};

  // ─── Validation ────────────────────────────────────────
  static const Map<String, String> enterFullName = {'ar': 'أدخل الاسم الكامل', 'en': 'Enter full name'};
  static const Map<String, String> enterCode = {'ar': 'أدخل الكود', 'en': 'Enter code'};
  static const Map<String, String> enterPhone = {'ar': 'أدخل رقم الهاتف', 'en': 'Enter phone number'};
  static const Map<String, String> enterPassword = {'ar': 'أدخل كلمة المرور', 'en': 'Enter password'};
  static const Map<String, String> passwordShort = {'ar': 'كلمة المرور قصيرة', 'en': 'Password too short'};
  static const Map<String, String> selectYear = {'ar': 'اختر السنة الدراسية', 'en': 'Select study year'};
  static const Map<String, String> selectLevel = {'ar': 'اختر المرحلة', 'en': 'Select level'};
  static const Map<String, String> selectTerm = {'ar': 'اختر الترم', 'en': 'Select term'};
  static const Map<String, String> selectLevelAndTerm = {'ar': 'اختر المرحلة والترم', 'en': 'Select level and term'};

  // ─── Pending screen ────────────────────────────────────
  static const Map<String, String> pendingTitle = {'ar': 'طلبك قيد المراجعة', 'en': 'Your Request is Under Review'};
  static const Map<String, String> pendingBody = {
    'ar': 'سيقوم الأدمن بمراجعة بياناتك وتحديد سنتك الدراسية قريباً.\nيُرجى التواصل مع إدارة المعهد للاستفسار.',
    'en': 'The admin will review your data and assign your study year soon.\nPlease contact the institute for inquiries.',
  };
  static const Map<String, String> dataReceived = {'ar': 'تم استلام بياناتك', 'en': 'Data received'};
  static const Map<String, String> awaitingApproval = {'ar': 'في انتظار موافقة الخادم', 'en': 'Awaiting servant approval'};

  // ─── Dashboard ─────────────────────────────────────────
  static const Map<String, String> superAdminDashboard = {'ar': 'لوحة التحكم الرئيسية', 'en': 'Super Admin Dashboard'};
  static const Map<String, String> adminDashboard = {'ar': 'لوحة الأدمن', 'en': 'Admin Dashboard'};
  static const Map<String, String> studentDashboard = {'ar': 'صفحتي', 'en': 'My Page'};
  static const Map<String, String> home = {'ar': 'الرئيسية', 'en': 'Home'};
  static const Map<String, String> students = {'ar': 'المخدومين', 'en': 'Served'};
  static const Map<String, String> quizzes = {'ar': 'الكويزات', 'en': 'Quizzes'};
  static const Map<String, String> graduates = {'ar': 'الخريجون', 'en': 'Graduates'};
  static const Map<String, String> myQuizzes = {'ar': 'كويزاتي', 'en': 'My Quizzes'};
  static const Map<String, String> myResults = {'ar': 'نتائجي', 'en': 'My Results'};
  static const Map<String, String> welcome = {'ar': 'أهلاً بك في معهد الكاروز', 'en': 'Welcome to Karoz'};
  static const Map<String, String> statistics = {'ar': 'الإحصائيات العامة', 'en': 'Statistics'};
  static const Map<String, String> quickActions = {'ar': 'إجراءات سريعة', 'en': 'Quick Actions'};
  static const Map<String, String> addStudent = {'ar': 'إضافة مخدوم', 'en': 'Add Served'};
  static const Map<String, String> createQuiz = {'ar': 'إنشاء كويز', 'en': 'Create Quiz'};
  static const Map<String, String> totalStudents = {'ar': 'إجمالي المخدومين', 'en': 'Total Served'};
  static const Map<String, String> totalQuizzes = {'ar': 'الكويزات', 'en': 'Quizzes'};
  static const Map<String, String> totalGraduates = {'ar': 'الخريجون', 'en': 'Graduates'};
  static const Map<String, String> admins = {'ar': 'الأدمنية', 'en': 'Admins'};
  static const Map<String, String> requests = {'ar': 'الطلبات', 'en': 'Requests'};
  static const Map<String, String> pendingLabel = {'ar': 'في الانتظار', 'en': 'Pending'};
  static const Map<String, String> results = {'ar': 'النتائج', 'en': 'Results'};
  static const Map<String, String> pendingUsersBanner = {'ar': 'مستخدم ينتظر الموافقة', 'en': 'user(s) awaiting approval'};

  // ─── Students screen ───────────────────────────────────
  static const Map<String, String> noStudentsFound = {'ar': 'لا يوجد مخدومين', 'en': 'No Served found'};
  static const Map<String, String> searchStudentsHint = {'ar': 'بحث بالاسم أو الهاتف أو الكود...', 'en': 'Search by name, phone, or code...'};
  static const Map<String, String> filterStudents = {'ar': 'فلترة المخدومين', 'en': 'Filter Served'};
  static const Map<String, String> addNewStudent = {'ar': 'إضافة مخدوم جديد', 'en': 'Add New Served'};
  static const Map<String, String> editStudent = {'ar': 'تعديل بيانات المخدوم', 'en': 'Edit Served'};
  static const Map<String, String> saveChanges = {'ar': 'حفظ التعديلات', 'en': 'Save Changes'};
  static const Map<String, String> savedSuccessfully = {'ar': 'تم الحفظ بنجاح ✓', 'en': 'Saved successfully ✓'};
  static const Map<String, String> saveFailed = {'ar': 'فشل الحفظ', 'en': 'Save failed'};
  static const Map<String, String> studentDeleted = {'ar': 'تم حذف الطالب', 'en': 'Student deleted'};
  static const Map<String, String> deleteConfirmTitle = {'ar': 'تأكيد الحذف', 'en': 'Confirm Delete'};
  static const Map<String, String> deleteConfirmBody = {'ar': 'هل تريد حذف "%s" نهائياً؟', 'en': 'Delete "%s" permanently?'};
  static const Map<String, String> status = {'ar': 'الحالة', 'en': 'Status'};
  static const Map<String, String> statusActive = {'ar': 'نشط', 'en': 'Active'};
  static const Map<String, String> statusPending = {'ar': 'منتظر', 'en': 'Pending'};
  static const Map<String, String> statusRepeated = {'ar': 'إعادة', 'en': 'Repeated'};
  static const Map<String, String> statusGraduated = {'ar': 'خريج', 'en': 'Graduated'};
  static const Map<String, String> statusFailed = {'ar': 'راسب', 'en': 'Failed'};

  // ─── Quizzes ────────────────────────────────────────────
  static const Map<String, String> noQuizzesYet = {'ar': 'لا توجد كويزات بعد', 'en': 'No quizzes yet'};
  static const Map<String, String> createNewQuiz = {'ar': 'إنشاء كويز جديد', 'en': 'Create New Quiz'};
  static const Map<String, String> quizTitle = {'ar': 'عنوان الكويز', 'en': 'Quiz Title'};
  static const Map<String, String> totalMark = {'ar': 'الدرجة الكلية', 'en': 'Total Mark'};
  static const Map<String, String> subject = {'ar': 'المادة', 'en': 'Subject'};
  static const Map<String, String> enterTitle = {'ar': 'أدخل العنوان', 'en': 'Enter the title'};
  static const Map<String, String> enterMark = {'ar': 'أدخل الدرجة', 'en': 'Enter the mark'};
  static const Map<String, String> selectSubject = {'ar': 'اختر المادة', 'en': 'Select a subject'};
  static const Map<String, String> addAtLeastOneQuestion = {'ar': 'أضف سؤالاً على الأقل', 'en': 'Add at least one question'};
  static const Map<String, String> questionsCount = {'ar': 'الأسئلة', 'en': 'Questions'};
  static const Map<String, String> addQuestion = {'ar': 'إضافة سؤال', 'en': 'Add Question'};
  static const Map<String, String> multipleChoice = {'ar': 'اختيار متعدد', 'en': 'Multiple Choice'};
  static const Map<String, String> trueFalse = {'ar': 'صح / خطأ', 'en': 'True / False'};
  static const Map<String, String> essay = {'ar': 'مقالي', 'en': 'Essay'};
  static const Map<String, String> quizCreated = {'ar': 'تم إنشاء الكويز بنجاح ✓', 'en': 'Quiz created successfully ✓'};
  static const Map<String, String> quizCreateFailed = {'ar': 'فشل الإنشاء', 'en': 'Creation failed'};
  static const Map<String, String> mark = {'ar': 'درجة', 'en': 'pts'};
  static const Map<String, String> submissions = {'ar': 'التسليمات', 'en': 'Submissions'};
  static const Map<String, String> needsGrading = {'ar': 'تحتاج تصحيح', 'en': 'Needs grading'};
  static const Map<String, String> noSubmissionsYet = {'ar': 'لا توجد تسليمات بعد', 'en': 'No submissions yet'};
  static const Map<String, String> viewSubmissions = {'ar': 'عرض التسليمات', 'en': 'View Submissions'};
  static const Map<String, String> gradedLabel = {'ar': 'مُصحَّح', 'en': 'Graded'};
  static const Map<String, String> pendingGradeLabel = {'ar': 'بانتظار التصحيح', 'en': 'Awaiting grading'};
  static const Map<String, String> grade = {'ar': 'تصحيح', 'en': 'Grade'};
  static const Map<String, String> submittedAt = {'ar': 'وقت التسليم', 'en': 'Submitted at'};

  // ─── Solve quiz ─────────────────────────────────────────
  static const Map<String, String> answerAllQuestions = {'ar': 'أجب على جميع الأسئلة أولاً', 'en': 'Answer all questions first'};
  static const Map<String, String> submitQuizBtn = {'ar': 'تسليم الكويز', 'en': 'Submit Quiz'};
  static const Map<String, String> quizSubmittedTitle = {'ar': 'تم تسليم الكويز', 'en': 'Quiz Submitted'};
  static const Map<String, String> quizSubmittedBody = {
    'ar': 'تم استلام إجاباتك بنجاح. ستظهر نتيجتك بعد مراجعة الخادم.',
    'en': 'Your answers were received. Your result will be available after servant review.',
  };
  static const Map<String, String> quizNotFound = {'ar': 'لم يتم العثور على الكويز', 'en': 'Quiz not found'};
  static const Map<String, String> writeYourAnswer = {'ar': 'اكتب إجابتك هنا...', 'en': 'Write your answer here...'};
  static const Map<String, String> trueLabel = {'ar': 'صح', 'en': 'True'};
  static const Map<String, String> falseLabel = {'ar': 'خطأ', 'en': 'False'};

  // ─── Timer ──────────────────────────────────────────────
  static const Map<String, String> timeLimit = {'ar': 'مدة الكويز (دقيقة)', 'en': 'Time Limit (minutes)'};
  static const Map<String, String> timeRemaining = {'ar': 'الوقت المتبقي', 'en': 'Time Remaining'};
  static const Map<String, String> timeUp = {'ar': 'انتهى الوقت', 'en': "Time's Up"};
  static const Map<String, String> timeUpBody = {
    'ar': 'انتهت مدة الكويز. تم إرسال إجاباتك المسجَّلة تلقائياً.',
    'en': 'Time is up. Your recorded answers were submitted automatically.',
  };

  // ─── Results (admin) ───────────────────────────────────
  static const Map<String, String> term1Report = {'ar': 'تقرير الترم الأول', 'en': 'First Term Report'};
  static const Map<String, String> term2Report = {'ar': 'تقرير الترم الثاني', 'en': 'Second Term Report'};
  static const Map<String, String> yearReport = {'ar': 'التقرير السنوي النهائي', 'en': 'Final Year Report'};
  static const Map<String, String> noResultsData = {'ar': 'لا توجد بيانات نتائج', 'en': 'No result data'};
  static const Map<String, String> totalScoreLabel = {'ar': 'إجمالي الدرجات', 'en': 'Total Score'};
  static const Map<String, String> chooseDecision = {'ar': 'اختر القرار:', 'en': 'Choose a decision:'};
  static const Map<String, String> chooseFinalDecision = {'ar': 'اختر القرار النهائي:', 'en': 'Choose the final decision:'};
  static const Map<String, String> takeDecision = {'ar': 'اتخاذ القرار', 'en': 'Take Decision'};
  static const Map<String, String> takeFinalDecision = {'ar': 'اتخاذ القرار النهائي', 'en': 'Take Final Decision'};
  static const Map<String, String> confirmDecision = {'ar': 'تأكيد القرار', 'en': 'Confirm Decision'};
  static const Map<String, String> confirmFinalDecision = {'ar': 'تأكيد القرار النهائي', 'en': 'Confirm Final Decision'};
  static const Map<String, String> decisionFailedTitle = {'ar': 'راسب', 'en': 'Failed'};
  static const Map<String, String> decisionFailedSub = {
    'ar': 'يُحذف المخدوم نهائياً من قاعدة البيانات',
    'en': 'The Served will be permanently removed from the database',
  };
  static const Map<String, String> decisionRepeatTerm1Title = {'ar': 'إعادة الترم الأول', 'en': 'Repeat First Term'};
  static const Map<String, String> decisionRepeatTerm1Sub = {
    'ar': 'يبقى في الترم الأول وتُصفَّر درجاته',
    'en': 'Stays in the first term and their score is reset',
  };
  static const Map<String, String> decisionContinueTitle = {'ar': 'متابعة', 'en': 'Continue'};
  static const Map<String, String> decisionContinueSub = {
    'ar': 'ينتقل للترم الثاني وتُحفظ درجاته',
    'en': 'Moves to the second term and their score is kept',
  };
  static const Map<String, String> decisionPassedTitle = {'ar': 'ناجح', 'en': 'Passed'};
  static const Map<String, String> decisionPassedSub = {
    'ar': 'ينتقل للمرحلة التالية أو يتخرج',
    'en': 'Moves to the next level or graduates',
  };
  static const Map<String, String> decisionRepeatYearTitle = {'ar': 'إعادة السنة', 'en': 'Repeat Year'};
  static const Map<String, String> decisionRepeatYearSub = {
    'ar': 'يُعاد لنفس المرحلة وتُصفَّر درجاته',
    'en': 'Repeats the same level and their score is reset',
  };
  static const Map<String, String> viewYearReport = {'ar': 'عرض التقرير السنوي النهائي', 'en': 'View Final Year Report'};
  static const Map<String, String> noQuizzesInTerm = {'ar': 'لا توجد كويزات في هذا الترم', 'en': 'No quizzes in this term'};
  static const Map<String, String> quizDetails = {'ar': 'تفاصيل الكويزات', 'en': 'Quiz Details'};
  static const Map<String, String> subjectQuizCol = {'ar': 'المادة / الكويز', 'en': 'Subject / Quiz'};
  static const Map<String, String> scoreCol = {'ar': 'الدرجة', 'en': 'Score'};
  static const Map<String, String> outOfCol = {'ar': '/ الكلية', 'en': '/ Total'};
  static const Map<String, String> totalLabel = {'ar': 'المجموع', 'en': 'Total'};
  static const Map<String, String> finalTotalLabel = {'ar': 'المجموع النهائي', 'en': 'Final Total'};
  static const Map<String, String> decisionExecuted = {'ar': 'تم تنفيذ القرار', 'en': 'Decision executed'};
  static const Map<String, String> decisionFailedExec = {'ar': 'فشل التنفيذ', 'en': 'Execution failed'};
  static const Map<String, String> statusPassedPromoted = {'ar': 'ناجح - تمت الترقية', 'en': 'Passed - Promoted'};
  static const Map<String, String> statusAwaiting = {'ar': 'قيد الانتظار', 'en': 'Awaiting decision'};
  static const Map<String, String> deleteStudentConfirm = {
    'ar': 'سيُحذف المخدوم "%s" نهائياً. هل أنت متأكد؟',
    'en': 'Served "%s" will be permanently deleted. Are you sure?',
  };
  static const Map<String, String> repeatTerm1Confirm = {
    'ar': 'سيُعاد المخدوم للترم الأول وتُصفَّر درجاته.',
    'en': 'The Served will repeat the first term and their score will be reset.',
  };
  static const Map<String, String> continueConfirm = {
    'ar': 'سينتقل المخدوم للترم الثاني.',
    'en': 'The Served will move to the second term.',
  };

  // ─── Graduates ──────────────────────────────────────────
  static const Map<String, String> noGraduatesYet = {'ar': 'لا يوجد خريجون بعد', 'en': 'No graduates yet'};
  static const Map<String, String> graduationDate = {'ar': 'تاريخ التخرج', 'en': 'Graduation Date'};

  static String get(Map<String, String> map, String lang) => map[lang] ?? map['ar'] ?? '';
}
