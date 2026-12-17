// ============================================================
// features/graduates/presentation/screens/graduates_screen.dart
// شاشة الخريجين + شاشة تصحيح المقالي (محدّثة وثنائية اللغة)
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/providers/language_provider.dart';

// ════════════════════════════════════════════════════════════
// شاشة الخريجين
// ════════════════════════════════════════════════════════════
class GraduatesScreen extends StatefulWidget {
  const GraduatesScreen({super.key});

  @override
  State<GraduatesScreen> createState() => _GraduatesScreenState();
}

class _GraduatesScreenState extends State<GraduatesScreen> {
  final ApiService _api = ApiService();
  List<GraduateModel> _graduates = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await _api.get(ApiConstants.graduates);
      setState(() {
        _graduates = (r.data as List).map((g) => GraduateModel.fromJson(g)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(title: AppStrings.get(AppStrings.graduates, l)),
      body: _loading
          ? const LoadingWidget()
          : _graduates.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.school_outlined, size: 72, color: AppColors.lightGrey),
                      const SizedBox(height: 16),
                      Text(AppStrings.get(AppStrings.noGraduatesYet, l),
                          style: const TextStyle(color: AppColors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.gold,
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _graduates.length,
                    itemBuilder: (_, i) => _GraduateCard(graduate: _graduates[i], lang: l),
                  ),
                ),
    );
  }
}

class _GraduateCard extends StatelessWidget {
  final GraduateModel graduate;
  final String lang;
  const _GraduateCard({required this.graduate, required this.lang});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd / MM / yyyy').format(graduate.graduationDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.goldGradient,
              ),
              child: const Icon(Icons.emoji_events, color: AppColors.darkBlue, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(graduate.studentName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkBlue)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.phone, size: 13, color: AppColors.grey),
                    const SizedBox(width: 4),
                    Text(graduate.phone, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.calendar_today, size: 13, color: AppColors.gold),
                    const SizedBox(width: 4),
                    Text('${AppStrings.get(AppStrings.graduationDate, lang)}: $dateStr',
                        style: const TextStyle(fontSize: 12, color: AppColors.gold)),
                  ]),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppGradients.goldGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                AppStrings.get(AppStrings.statusGraduated, lang),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: AppColors.darkBlue, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// شاشة تصحيح المقالي - تجلب الإجابة الحقيقية للطالب
// ════════════════════════════════════════════════════════════
class EssayGradingScreen extends StatefulWidget {
  final int studentId;
  final int quizId;

  const EssayGradingScreen({
    super.key,
    required this.studentId,
    required this.quizId,
  });

  @override
  State<EssayGradingScreen> createState() => _EssayGradingScreenState();
}

class _EssayGradingScreenState extends State<EssayGradingScreen> {
  final ApiService _api = ApiService();
  List<Map<String, dynamic>> _essayAnswers = [];
  bool _loading = true;
  final Map<int, TextEditingController> _marksControllers = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadEssayAnswers();
  }

  /// ✅ يجلب إجابات الطالب الحقيقية من /quizzes/{id}/answers/{studentId}
  /// بدلاً من تركها فاضية دائماً
  Future<void> _loadEssayAnswers() async {
    setState(() => _loading = true);
    try {
      final quizResponse = await _api.get('${ApiConstants.quizzes}/${widget.quizId}');
      final quiz = QuizModel.fromJson(quizResponse.data);

      final answersResponse = await _api.get(
        '${ApiConstants.quizzes}/${widget.quizId}/answers/${widget.studentId}',
      );
      final answersData = answersResponse.data as List;

      final essayQuestions = quiz.questions.where((q) => q.questionType == 'Essay').toList();

      setState(() {
        _essayAnswers = essayQuestions.map((q) {
          final matching = answersData.firstWhere(
            (a) => a['questionId'] == q.id,
            orElse: () => null,
          );
          return {
            'questionId': q.id,
            'questionText': q.questionText,
            'maxMarks': q.marks,
            'answerText': matching != null ? (matching['answerGiven'] ?? '') : '',
            'marksObtained': matching != null ? (matching['marksObtained'] ?? 0).toDouble() : 0.0,
          };
        }).toList();

        for (final a in _essayAnswers) {
          _marksControllers[a['questionId']] =
              TextEditingController(text: (a['marksObtained'] as double) > 0 ? '${a['marksObtained']}' : '');
        }
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveGrades() async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    setState(() => _saving = true);

    for (final answer in _essayAnswers) {
      final questionId = answer['questionId'] as int;
      final marksText = _marksControllers[questionId]?.text ?? '0';
      final marks = double.tryParse(marksText) ?? 0;
      final maxMarks = answer['maxMarks'] as double;

      if (marks > maxMarks) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'الدرجة لا يمكن أن تتجاوز $maxMarks' : 'Mark cannot exceed $maxMarks',
          isError: true,
        );
        setState(() => _saving = false);
        return;
      }

      try {
        await _api.put(ApiConstants.gradeEssay, data: {
          'studentId': widget.studentId,
          'questionId': questionId,
          'marksObtained': marks,
        });
      } catch (e) {
        if (mounted) {
          showKarozSnackbar(
            context,
            l == 'ar' ? 'خطأ في حفظ بعض الدرجات' : 'Error saving some grades',
            isError: true,
          );
        }
      }
    }

    setState(() => _saving = false);
    if (mounted) {
      showKarozSnackbar(
        context,
        l == 'ar' ? 'تم حفظ جميع الدرجات بنجاح ✓' : 'All grades saved successfully ✓',
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(
          title: l == 'ar' ? 'تصحيح الأسئلة المقالية' : 'Grade Essay Questions'),
      body: _loading
          ? const LoadingWidget()
          : _essayAnswers.isEmpty
              ? Center(
                  child: Text(
                    l == 'ar' ? 'لا توجد أسئلة مقالية في هذا الكويز' : 'No essay questions in this quiz',
                    style: const TextStyle(color: AppColors.grey),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.info_outline, color: AppColors.gold),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l == 'ar'
                                  ? 'راجع إجابة الطالب وأدخل الدرجة المناسبة لكل سؤال'
                                  : 'Review the student answer and enter the appropriate mark for each question',
                              style: const TextStyle(fontSize: 13, color: AppColors.darkBlue),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      ..._essayAnswers.asMap().entries.map((entry) {
                        final i = entry.key;
                        final ans = entry.value;
                        final qId = ans['questionId'] as int;
                        final maxMarks = ans['maxMarks'] as double;
                        final answerText = ans['answerText'] as String;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkBlue,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      l == 'ar' ? 'سؤال ${i + 1}' : 'Question ${i + 1}',
                                      style: const TextStyle(
                                          color: AppColors.gold,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    l == 'ar' ? 'من $maxMarks درجة' : 'Out of $maxMarks pts',
                                    style: const TextStyle(
                                        color: AppColors.gold, fontWeight: FontWeight.bold),
                                  ),
                                ]),
                                const SizedBox(height: 10),
                                Text(ans['questionText'],
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkBlue)),
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.offWhite,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.lightGrey),
                                  ),
                                  child: Text(
                                    answerText.isEmpty
                                        ? (l == 'ar' ? '(لم يُجب الطالب)' : '(Student did not answer)')
                                        : answerText,
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: answerText.isEmpty ? AppColors.grey : AppColors.darkBlue),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _marksControllers[qId],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      decoration: InputDecoration(
                                        labelText: l == 'ar'
                                            ? 'الدرجة (من $maxMarks)'
                                            : 'Mark (out of $maxMarks)',
                                        prefixIcon: const Icon(Icons.grade, color: AppColors.gold),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: AppColors.gold, width: 2),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(children: [
                                    _QuickGradeButton(
                                      label: l == 'ar' ? 'كامل' : 'Full',
                                      onTap: () => _marksControllers[qId]?.text = maxMarks.toString(),
                                    ),
                                    const SizedBox(height: 4),
                                    _QuickGradeButton(
                                      label: l == 'ar' ? 'صفر' : 'Zero',
                                      onTap: () => _marksControllers[qId]?.text = '0',
                                      color: AppColors.error,
                                    ),
                                  ]),
                                ]),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      PrimaryButton(
                        label: l == 'ar' ? 'حفظ جميع الدرجات' : 'Save All Grades',
                        icon: Icons.save,
                        isLoading: _saving,
                        onPressed: _saveGrades,
                      ),
                    ],
                  ),
                ),
    );
  }

  @override
  void dispose() {
    for (final ctrl in _marksControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }
}

class _QuickGradeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _QuickGradeButton({
    required this.label,
    required this.onTap,
    this.color = AppColors.success,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
