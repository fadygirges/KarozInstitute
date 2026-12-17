// ============================================================
// features/dashboard/presentation/screens/student_dashboard.dart
// داشبورد الطالب - كويزات مرحلته فقط - بدون عرض النتائج
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final ApiService _api   = ApiService();
  StudentModel? _student;
  List<QuizModel> _quizzes = [];
  bool _loading = true;
  int  _tab     = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth      = context.read<AuthProvider>();
    final studentId = auth.studentId;
    if (studentId == null) return;

    setState(() => _loading = true);
    try {
      // جلب بيانات الطالب
      final sr = await _api.get(ApiConstants.studentById(studentId));
      final student = StudentModel.fromJson(sr.data);

      // جلب كويزات مرحلة الطالب فقط
      final qr = await _api.get(ApiConstants.quizzes, queryParams: {
        'levelId': student.levelId,
        'termId':  student.termId,
      });
      final quizzes = (qr.data as List)
          .map((q) => QuizModel.fromJson(q))
          .toList();

      setState(() {
        _student  = student;
        _quizzes  = quizzes;
        _loading  = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(AppStrings.studentDashboard, l)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppGradients.primaryGradient),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: AppColors.gold),
            onPressed: () => lang.toggleLanguage(),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.gold),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const LoadingWidget()
          : IndexedStack(
        index: _tab,
        children: [
          _HomeTab(student: _student, quizzes: _quizzes, onRefresh: _loadData),
          _QuizzesTab(quizzes: _quizzes, studentId: auth.studentId ?? 0),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: AppStrings.get(AppStrings.home, l),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.quiz_outlined),
            activeIcon: const Icon(Icons.quiz),
            label: AppStrings.get(AppStrings.myQuizzes, l),
          ),
        ],
      ),
    );
  }
}

// ─── تبويب الرئيسية ─────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  final StudentModel? student;
  final List<QuizModel> quizzes;
  final VoidCallback onRefresh;

  const _HomeTab({
    required this.student,
    required this.quizzes,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    if (student == null) {
      return Center(
        child: Text(l == 'ar' ? 'تعذر تحميل بياناتك' : 'Failed to load your data',
            style: const TextStyle(color: AppColors.grey)),
      );
    }

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة الطالب
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppGradients.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: AppColors.gold.withOpacity(0.2),
                  radius: 32,
                  child: Text(
                    student!.fullName.isNotEmpty
                        ? student!.fullName[0].toUpperCase() : '؟',
                    style: const TextStyle(
                        color: AppColors.gold, fontSize: 26,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student!.fullName, style: const TextStyle(
                        color: AppColors.white, fontSize: 18,
                        fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(student!.levelName, style: const TextStyle(
                        color: AppColors.lightGold, fontSize: 13)),
                    Text(
                      student!.termNumber == 1
                          ? (l == 'ar' ? 'الترم الأول' : 'First Term')
                          : (l == 'ar' ? 'الترم الثاني' : 'Second Term'),
                      style: const TextStyle(
                          color: AppColors.offWhite, fontSize: 12),
                    ),
                  ],
                )),
                // شارة الحالة
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    student!.statusLabel(l),
                    style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),

            // بيانات سريعة
            Row(children: [
              Expanded(child: _InfoTile(
                icon: Icons.phone,
                label: l == 'ar' ? 'الهاتف' : 'Phone',
                value: student!.phone,
              )),
              const SizedBox(width: 12),
              Expanded(child: _InfoTile(
                icon: Icons.quiz,
                label: l == 'ar' ? 'الكويزات' : 'Quizzes',
                value: quizzes.length.toString(),
              )),
            ]),
            const SizedBox(height: 12),

            if (student!.studentCode != null) ...[
              _InfoTile(
                icon: Icons.badge,
                label: l == 'ar' ? 'الكود' : 'Code',
                value: student!.studentCode!,
              ),
              const SizedBox(height: 12),
            ],

            // لا تُعرض النتائج للطالب - فقط رسالة توضيحية
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkBlue.withOpacity(0.15)),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline, color: AppColors.darkBlue, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  l == 'ar'
                      ? 'نتائجك وحالتك الدراسية يتم تحديدها من قِبَل الخادم'
                      : 'Your results and study status are determined by the servant',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.darkBlue),
                )),
              ]),
            ),
            const SizedBox(height: 20),

            // كويزات متاحة
            if (quizzes.isNotEmpty) ...[
              Text(
                l == 'ar' ? 'الكويزات المتاحة' : 'Available Quizzes',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue),
              ),
              const SizedBox(height: 10),
              ...quizzes.take(3).map((q) => _QuizCard(quiz: q, studentId: 0)),
            ] else
              Center(
                child: Column(children: [
                  const Icon(Icons.quiz_outlined, size: 52, color: AppColors.lightGrey),
                  const SizedBox(height: 10),
                  Text(
                    l == 'ar' ? 'لا توجد كويزات متاحة حالياً' : 'No quizzes available yet',
                    style: const TextStyle(color: AppColors.grey),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── تبويب الكويزات ──────────────────────────────────────────
class _QuizzesTab extends StatelessWidget {
  final List<QuizModel> quizzes;
  final int studentId;

  const _QuizzesTab({required this.quizzes, required this.studentId});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    if (quizzes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.quiz_outlined, size: 64, color: AppColors.lightGrey),
            const SizedBox(height: 16),
            Text(
              l == 'ar' ? 'لا توجد كويزات في مرحلتك الحالية' : 'No quizzes in your current level',
              style: const TextStyle(color: AppColors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: quizzes.length,
      itemBuilder: (_, i) => _QuizCard(quiz: quizzes[i], studentId: studentId),
    );
  }
}

// ─── بطاقة كويز ──────────────────────────────────────────────
class _QuizCard extends StatelessWidget {
  final QuizModel quiz;
  final int studentId;

  const _QuizCard({required this.quiz, required this.studentId});

  String _formatDateTime(DateTime dt, String l) {
    final twoDigits = (int n) => n.toString().padLeft(2, '0');
    final datePart = '${twoDigits(dt.day)}/${twoDigits(dt.month)}/${dt.year}';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? (l == 'ar' ? 'م' : 'PM') : (l == 'ar' ? 'ص' : 'AM');
    final timePart = '${twoDigits(hour12)}:${twoDigits(dt.minute)} $period';
    return '$datePart  $timePart';
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    final statusColor = quiz.isClosed
        ? AppColors.error
        : quiz.isNotStarted
            ? AppColors.grey
            : AppColors.success;
    final statusLabel = quiz.isClosed
        ? (l == 'ar' ? 'مُقفل' : 'Closed')
        : quiz.isNotStarted
            ? (l == 'ar' ? 'لم يبدأ' : 'Not started')
            : (l == 'ar' ? 'نشط الآن' : 'Active now');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(quiz.title, style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 15,
                  color: AppColors.darkBlue)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: AppGradients.goldGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${quiz.totalMark} ${l == 'ar' ? 'د' : 'pts'}',
                  style: const TextStyle(fontWeight: FontWeight.bold,
                      color: AppColors.darkBlue, fontSize: 13)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(quiz.subjectName, style: const TextStyle(
              color: AppColors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Row(children: [
            Text('${quiz.questions.length} ${l == 'ar' ? 'سؤال' : 'questions'}',
                style: const TextStyle(color: AppColors.lightBlue, fontSize: 12)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(statusLabel,
                  style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 10),

          // ✅ معلومات وقت البدء/الانتهاء
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.play_circle_outline, size: 13, color: AppColors.grey),
                const SizedBox(width: 5),
                Text(
                  '${l == 'ar' ? 'البدء' : 'Starts'}: ${_formatDateTime(quiz.startAt, l)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.lock_clock_outlined, size: 13, color: AppColors.grey),
                const SizedBox(width: 5),
                Text(
                  '${l == 'ar' ? 'الانتهاء' : 'Ends'}: ${_formatDateTime(quiz.endAt, l)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: quiz.isActive
                ? ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: Text(l == 'ar' ? 'حل الكويز' : 'Take Quiz'),
                    onPressed: () => Navigator.pushNamed(
                      context, '/solve-quiz',
                      arguments: {
                        'quizId':    quiz.id,
                        'studentId': studentId,
                      },
                    ),
                  )
                : OutlinedButton.icon(
                    icon: Icon(
                      quiz.isClosed ? Icons.lock_outline : Icons.schedule,
                      size: 18,
                      color: AppColors.grey,
                    ),
                    label: Text(
                      quiz.isClosed
                          ? (l == 'ar' ? 'انتهى الوقت' : 'Time ended')
                          : (l == 'ar' ? 'لم يحن الوقت' : 'Not yet available'),
                      style: const TextStyle(color: AppColors.grey),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.lightGrey),
                    ),
                    onPressed: null,
                  ),
          ),
        ]),
      ),
    );
  }
}

// ─── Info Tile ────────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Icon(icon, color: AppColors.gold, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.grey)),
            Text(value, style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkBlue)),
          ],
        )),
      ]),
    ),
  );
}
