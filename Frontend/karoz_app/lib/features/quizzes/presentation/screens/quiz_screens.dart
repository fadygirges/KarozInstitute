// ============================================================
// features/quizzes/presentation/screens/quiz_screens.dart
// شاشات الكويز: قائمة + إنشاء + حل + تسليمات + تصحيح المقالي
// نسخة مصححة:
// - المرحلة في إنشاء الكويز تُقيَّد بمرحلة الأدمن (SuperAdmin يرى الكل)
// - قائمة الكويزات تعرض عدد التسليمات وتفتح شاشة التسليمات الحقيقية
// - الطالب لا يرى نتيجته بعد التسليم (تظهر فقط للأدمن)
// - ثنائية اللغة بالكامل
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// ────────────────────────────────────────────────────────────
// 1) شاشة قائمة الكويزات (للأدمن)
// ────────────────────────────────────────────────────────────
class QuizzesListScreen extends StatefulWidget {
  const QuizzesListScreen({super.key});

  @override
  State<QuizzesListScreen> createState() => _QuizzesListScreenState();
}

class _QuizzesListScreenState extends State<QuizzesListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadQuizzes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(title: AppStrings.get(AppStrings.quizzes, l), actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: AppColors.gold),
          onPressed: () => Navigator.pushNamed(context, '/create-quiz'),
        ),
      ]),
      body: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: () => context.read<QuizProvider>().loadQuizzes(),
        child: Consumer<QuizProvider>(
          builder: (_, provider, __) {
            if (provider.isLoading) return const LoadingWidget();
            if (provider.error != null) {
              return KarozErrorWidget(
                message: provider.error!,
                onRetry: () => context.read<QuizProvider>().loadQuizzes(),
              );
            }
            if (provider.quizzes.isEmpty) {
              return Center(
                child: Text(AppStrings.get(AppStrings.noQuizzesYet, l),
                    style: const TextStyle(color: AppColors.grey)),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.quizzes.length,
              itemBuilder: (_, i) {
                final q = provider.quizzes[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/quiz-submissions',
                      arguments: {'quizId': q.id, 'quizTitle': q.title},
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.darkBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.quiz, color: AppColors.darkBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(q.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(
                                '${q.subjectName} • ${q.levelName} - ${l == 'ar' ? 'ترم' : 'Term'} ${q.termNumber}',
                                style: const TextStyle(fontSize: 12, color: AppColors.grey),
                              ),
                              const SizedBox(height: 6),
                              Row(children: [
                                _timeStatusBadge(q, l),
                                const SizedBox(width: 6),
                                _Badge(
                                  icon: Icons.people_alt_outlined,
                                  label: '${q.submissionsCount} ${AppStrings.get(AppStrings.submissions, l)}',
                                  color: AppColors.lightBlue,
                                ),
                                const SizedBox(width: 6),
                                if (q.pendingGradingCount > 0)
                                  _Badge(
                                    icon: Icons.edit_note,
                                    label: '${q.pendingGradingCount} ${AppStrings.get(AppStrings.needsGrading, l)}',
                                    color: AppColors.warning,
                                  ),
                              ]),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${q.totalMark}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, color: AppColors.gold, fontSize: 18)),
                            Text(AppStrings.get(AppStrings.mark, l),
                                style: const TextStyle(fontSize: 10, color: AppColors.grey)),
                          ],
                        ),
                      ]),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// ✅ شارة تعرض حالة الكويز الزمنية: لم يبدأ / نشط / مُقفل
Widget _timeStatusBadge(QuizModel q, String l) {
  if (q.isNotStarted) {
    return _Badge(
      icon: Icons.schedule,
      label: l == 'ar' ? 'لم يبدأ' : 'Not started',
      color: AppColors.grey,
    );
  }
  if (q.isClosed) {
    return _Badge(
      icon: Icons.lock_clock,
      label: l == 'ar' ? 'مُقفل' : 'Closed',
      color: AppColors.error,
    );
  }
  return _Badge(
    icon: Icons.play_circle_outline,
    label: l == 'ar' ? 'نشط الآن' : 'Active now',
    color: AppColors.success,
  );
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Badge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
        ]),
      );
}

// ────────────────────────────────────────────────────────────
// 2) شاشة تسليمات كويز معين - يضغط الأدمن على كويز فيرى من سلّمه
// ────────────────────────────────────────────────────────────
class QuizSubmissionsScreen extends StatefulWidget {
  final int quizId;
  final String quizTitle;
  const QuizSubmissionsScreen({super.key, required this.quizId, required this.quizTitle});

  @override
  State<QuizSubmissionsScreen> createState() => _QuizSubmissionsScreenState();
}

class _QuizSubmissionsScreenState extends State<QuizSubmissionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadSubmissions(widget.quizId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(title: widget.quizTitle),
      body: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: () => context.read<QuizProvider>().loadSubmissions(widget.quizId),
        child: Consumer<QuizProvider>(
          builder: (_, provider, __) {
            if (provider.isLoading) return const LoadingWidget();
            if (provider.error != null) {
              return KarozErrorWidget(
                message: provider.error!,
                onRetry: () => context.read<QuizProvider>().loadSubmissions(widget.quizId),
              );
            }
            if (provider.submissions.isEmpty) {
              return Center(
                child: Text(AppStrings.get(AppStrings.noSubmissionsYet, l),
                    style: const TextStyle(color: AppColors.grey)),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.submissions.length,
              itemBuilder: (_, i) {
                final s = provider.submissions[i];
                final dateStr = DateFormat('dd/MM/yyyy hh:mm a').format(s.submittedAt);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.darkBlue.withOpacity(0.1),
                      child: Text(
                        s.studentName.isNotEmpty ? s.studentName[0] : '؟',
                        style: const TextStyle(color: AppColors.darkBlue, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(s.studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${AppStrings.get(AppStrings.submittedAt, l)}: $dateStr',
                            style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (s.isGraded ? AppColors.success : AppColors.warning).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s.isGraded
                                ? AppStrings.get(AppStrings.gradedLabel, l)
                                : AppStrings.get(AppStrings.pendingGradeLabel, l),
                            style: TextStyle(
                                fontSize: 11,
                                color: s.isGraded ? AppColors.success : AppColors.warning),
                          ),
                        ),
                      ],
                    ),
                    trailing: s.hasEssay
                        ? ElevatedButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              '/grade-essay',
                              arguments: {'studentId': s.studentId, 'quizId': widget.quizId},
                            ),
                            style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                            child: Text(AppStrings.get(AppStrings.grade, l), style: const TextStyle(fontSize: 12)),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${s.totalScore}/${s.maxScore}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkBlue)),
                            ],
                          ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// 3) شاشة إنشاء كويز جديد
// ✅ المرحلة تُقيَّد بمرحلة الأدمن (Admin) - SuperAdmin فقط يرى الكل
// ────────────────────────────────────────────────────────────
class CreateQuizScreen extends StatefulWidget {
  const CreateQuizScreen({super.key});

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _totalMarkCtrl = TextEditingController();

  List<LevelModel> _levels = [];
  int? _selectedLevelId;
  int? _selectedTermId;
  int? _selectedSubjectId;
  List<SubjectModel> _subjects = [];
  final List<Map<String, dynamic>> _questions = [];
  bool _isLoading = false;

  // ✅ مدة الكويز: بداية ونهاية
  DateTime? _startAt;
  DateTime? _endAt;

  @override
  void initState() {
    super.initState();
    _loadLevels();
  }

  /// يفتح منتقي التاريخ ثم منتقي الوقت ويُعيد DateTime مدمج
  Future<void> _pickDateTime(bool isStart) async {
    final now = DateTime.now();
    final initial = isStart ? (_startAt ?? now) : (_endAt ?? _startAt ?? now);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: isStart ? now.subtract(const Duration(minutes: 1)) : (_startAt ?? now),
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (pickedTime == null) return;

    final combined = DateTime(
      pickedDate.year, pickedDate.month, pickedDate.day,
      pickedTime.hour, pickedTime.minute,
    );

    setState(() {
      if (isStart) {
        _startAt = combined;
        // إن كانت النهاية قبل البداية الجديدة، نصفّرها لإجبار إعادة الاختيار
        if (_endAt != null && !_endAt!.isAfter(combined)) {
          _endAt = null;
        }
      } else {
        _endAt = combined;
      }
    });
  }

  String _formatDateTime(DateTime dt, String l) {
    final twoDigits = (int n) => n.toString().padLeft(2, '0');
    final datePart = '${twoDigits(dt.day)}/${twoDigits(dt.month)}/${dt.year}';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12
        ? (l == 'ar' ? 'م' : 'PM')
        : (l == 'ar' ? 'ص' : 'AM');
    final timePart = '${twoDigits(hour12)}:${twoDigits(dt.minute)} $period';
    return '$datePart  •  $timePart';
  }

  Future<void> _loadLevels() async {
    try {
      final auth = context.read<AuthProvider>();
      final api = ApiService();
      final r = await api.get(ApiConstants.levels);
      var all = (r.data as List).map((l) => LevelModel.fromJson(l)).toList();

      // ✅ تقييد المرحلة بمرحلة الأدمن - SuperAdmin (adminLevelIds فاضية) يرى الكل
      if (!auth.isSuperAdmin && auth.adminLevelIds.isNotEmpty) {
        all = all.where((lv) => auth.adminLevelIds.contains(lv.id)).toList();
      }

      setState(() {
        _levels = all;
        // إن كان عند الأدمن مرحلة واحدة فقط، تُختار تلقائياً
        if (_levels.length == 1) {
          _selectedLevelId = _levels.first.id;
        }
      });
    } catch (_) {}
  }

  Future<void> _loadSubjects() async {
    if (_selectedLevelId == null || _selectedTermId == null) return;
    try {
      final api = ApiService();
      final r = await api.get(ApiConstants.subjects,
          queryParams: {'levelId': _selectedLevelId, 'termId': _selectedTermId});
      setState(() {
        _subjects = (r.data as List).map((s) => SubjectModel.fromJson(s)).toList();
      });
    } catch (_) {}
  }

  void _addQuestion(String type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QuestionFormSheet(
        questionType: type,
        onAdded: (q) {
          setState(() => _questions.add(q));
        },
      ),
    );
  }

  Future<void> _createQuiz() async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLevelId == null || _selectedTermId == null) {
      showKarozSnackbar(context, AppStrings.get(AppStrings.selectLevelAndTerm, l), isError: true);
      return;
    }
    if (_selectedSubjectId == null) {
      showKarozSnackbar(context, AppStrings.get(AppStrings.selectSubject, l), isError: true);
      return;
    }
    if (_questions.isEmpty) {
      showKarozSnackbar(context, AppStrings.get(AppStrings.addAtLeastOneQuestion, l), isError: true);
      return;
    }
    if (_startAt == null || _endAt == null) {
      showKarozSnackbar(
        context,
        l == 'ar' ? 'حدد تاريخ ووقت بدء وانتهاء الكويز' : 'Select the quiz start and end date/time',
        isError: true,
      );
      return;
    }
    if (!_endAt!.isAfter(_startAt!)) {
      showKarozSnackbar(
        context,
        l == 'ar' ? 'وقت الانتهاء يجب أن يكون بعد وقت البدء' : 'End time must be after start time',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await context.read<QuizProvider>().createQuiz(
          subjectId: _selectedSubjectId!,
          termId: _selectedTermId!,
          levelId: _selectedLevelId!,
          title: _titleCtrl.text.trim(),
          totalMark: double.tryParse(_totalMarkCtrl.text) ?? 0,
          startAt: _startAt!,
          endAt: _endAt!,
          questions: _questions,
        );
    setState(() => _isLoading = false);

    if (mounted) {
      showKarozSnackbar(
        context,
        success ? AppStrings.get(AppStrings.quizCreated, l) : (context.read<QuizProvider>().error ?? AppStrings.get(AppStrings.quizCreateFailed, l)),
        isError: !success,
      );
      if (success) Navigator.pop(context);
    }
  }

  List<TermModel> get _availableTerms {
    if (_selectedLevelId == null) return [];
    return _levels
        .firstWhere((l) => l.id == _selectedLevelId,
            orElse: () => LevelModel(id: 0, name: '', orderNumber: 0, terms: []))
        .terms;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;
    final auth = context.watch<AuthProvider>();
    final levelLocked = !auth.isSuperAdmin && _levels.length == 1;

    return Scaffold(
      appBar: KarozAppBar(title: AppStrings.get(AppStrings.createNewQuiz, l)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.get(AppStrings.quizTitle, l),
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (v) => v?.isEmpty == true ? AppStrings.get(AppStrings.enterTitle, l) : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _totalMarkCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppStrings.get(AppStrings.totalMark, l),
                  prefixIcon: const Icon(Icons.score),
                ),
                validator: (v) => v?.isEmpty == true ? AppStrings.get(AppStrings.enterMark, l) : null,
              ),
              const SizedBox(height: 12),

              // ✅ خانة بدء الكويز: يوم + تاريخ + ساعة
              _DateTimeField(
                label: l == 'ar' ? 'بداية الكويز (التاريخ والساعة)' : 'Quiz Start (Date & Time)',
                icon: Icons.play_circle_outline,
                value: _startAt,
                placeholder: l == 'ar' ? 'اختر تاريخ ووقت البدء' : 'Select start date & time',
                formattedValue: _startAt != null ? _formatDateTime(_startAt!, l) : null,
                onTap: () => _pickDateTime(true),
              ),
              const SizedBox(height: 12),

              // ✅ خانة انتهاء وقفل الكويز: يوم + تاريخ + ساعة
              _DateTimeField(
                label: l == 'ar' ? 'انتهاء الكويز وقفله (التاريخ والساعة)' : 'Quiz End & Lock (Date & Time)',
                icon: Icons.lock_clock_outlined,
                value: _endAt,
                placeholder: l == 'ar' ? 'اختر تاريخ ووقت الانتهاء' : 'Select end date & time',
                formattedValue: _endAt != null ? _formatDateTime(_endAt!, l) : null,
                enabled: _startAt != null,
                onTap: () => _pickDateTime(false),
              ),
              const SizedBox(height: 12),

              // ✅ المرحلة - معطّلة ومثبّتة لو الأدمن عنده مرحلة واحدة فقط
              DropdownButtonFormField<int>(
                value: _selectedLevelId,
                decoration: InputDecoration(
                  labelText: AppStrings.get(AppStrings.studyLevel, l),
                  prefixIcon: const Icon(Icons.layers_outlined),
                ),
                items: _levels.map((lv) => DropdownMenuItem(value: lv.id, child: Text(lv.name))).toList(),
                onChanged: levelLocked
                    ? null
                    : (v) {
                        setState(() {
                          _selectedLevelId = v;
                          _selectedTermId = null;
                          _selectedSubjectId = null;
                        });
                      },
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                value: _selectedTermId,
                decoration: InputDecoration(labelText: AppStrings.get(AppStrings.term, l)),
                items: _availableTerms.map((t) => DropdownMenuItem(value: t.id, child: Text(t.termName(l)))).toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedTermId = v;
                    _selectedSubjectId = null;
                  });
                  _loadSubjects();
                },
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                value: _selectedSubjectId,
                decoration: InputDecoration(labelText: AppStrings.get(AppStrings.subject, l)),
                items: _subjects.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                onChanged: (v) => setState(() => _selectedSubjectId = v),
              ),
              const SizedBox(height: 20),

              if (_questions.isNotEmpty) ...[
                Text('${AppStrings.get(AppStrings.questionsCount, l)} (${_questions.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkBlue)),
                const SizedBox(height: 8),
                ..._questions.asMap().entries.map((e) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: _questionTypeIcon(e.value['questionType']),
                        title: Text(e.value['questionText'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${e.value['marks']} ${AppStrings.get(AppStrings.mark, l)}',
                            style: const TextStyle(color: AppColors.gold)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                          onPressed: () => setState(() => _questions.removeAt(e.key)),
                        ),
                      ),
                    )),
                const SizedBox(height: 12),
              ],

              Text(AppStrings.get(AppStrings.addQuestion, l),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkBlue)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: _AddQuestionChip(
                    label: AppStrings.get(AppStrings.multipleChoice, l),
                    icon: Icons.radio_button_checked,
                    onTap: () => _addQuestion('MultipleChoice'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _AddQuestionChip(
                    label: AppStrings.get(AppStrings.trueFalse, l),
                    icon: Icons.check_circle_outline,
                    onTap: () => _addQuestion('TrueFalse'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _AddQuestionChip(
                    label: AppStrings.get(AppStrings.essay, l),
                    icon: Icons.edit_note,
                    onTap: () => _addQuestion('Essay'),
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              PrimaryButton(
                label: AppStrings.get(AppStrings.createQuiz, l),
                isLoading: _isLoading,
                onPressed: _createQuiz,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _questionTypeIcon(String? type) {
    switch (type) {
      case 'MultipleChoice':
        return const Icon(Icons.radio_button_checked, color: AppColors.darkBlue);
      case 'TrueFalse':
        return const Icon(Icons.check_circle_outline, color: AppColors.success);
      case 'Essay':
        return const Icon(Icons.edit_note, color: AppColors.gold);
      default:
        return const Icon(Icons.help_outline);
    }
  }
}

// ─── حقل اختيار تاريخ ووقت (للبداية والنهاية) ────────────────
class _DateTimeField extends StatelessWidget {
  final String label;
  final IconData icon;
  final DateTime? value;
  final String placeholder;
  final String? formattedValue;
  final VoidCallback onTap;
  final bool enabled;

  const _DateTimeField({
    required this.label,
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.formattedValue,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: enabled ? AppColors.gold : AppColors.grey),
          enabled: enabled,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                formattedValue ?? placeholder,
                style: TextStyle(
                  color: formattedValue != null ? AppColors.darkBlue : AppColors.grey,
                  fontWeight: formattedValue != null ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Icon(Icons.calendar_month, size: 18, color: enabled ? AppColors.gold : AppColors.grey),
          ],
        ),
      ),
    );
  }
}

class _AddQuestionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _AddQuestionChip({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: [
            Icon(icon, color: AppColors.gold, size: 22),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.darkBlue), textAlign: TextAlign.center),
          ]),
        ),
      );
}

// ─── نموذج إضافة سؤال ────────────────────────────────────────
class _QuestionFormSheet extends StatefulWidget {
  final String questionType;
  final Function(Map<String, dynamic>) onAdded;
  const _QuestionFormSheet({required this.questionType, required this.onAdded});

  @override
  State<_QuestionFormSheet> createState() => _QuestionFormSheetState();
}

class _QuestionFormSheetState extends State<_QuestionFormSheet> {
  final _textCtrl = TextEditingController();
  final _marksCtrl = TextEditingController();
  final List<Map<String, dynamic>> _options = [];
  final _optionCtrl = TextEditingController();
  int? _correctOptionIndex;
  bool? _correctTrueFalse;

  void _addOption() {
    if (_optionCtrl.text.trim().isEmpty) return;
    setState(() {
      _options.add({'optionText': _optionCtrl.text.trim(), 'isCorrect': false});
      _optionCtrl.clear();
    });
  }

  void _submit() {
    final l = context.read<LanguageProvider>().locale.languageCode;
    if (_textCtrl.text.isEmpty || _marksCtrl.text.isEmpty) return;

    List<Map<String, dynamic>> options = [];

    if (widget.questionType == 'MultipleChoice') {
      if (_options.length < 2 || _correctOptionIndex == null) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'أضف خيارات وحدد الإجابة الصحيحة' : 'Add options and select the correct answer',
          isError: true,
        );
        return;
      }
      options = _options
          .asMap()
          .entries
          .map((e) => {'optionText': e.value['optionText'], 'isCorrect': e.key == _correctOptionIndex})
          .toList();
    } else if (widget.questionType == 'TrueFalse') {
      if (_correctTrueFalse == null) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'حدد الإجابة الصحيحة' : 'Select the correct answer',
          isError: true,
        );
        return;
      }
      // ملاحظة: نص الخيار يُخزَّن بالعربي دائماً كقيمة بيانات (صح/خطأ)
      // وهذا يطابق ما يُخزَّن عند حل الطالب في _TFButton أدناه - متسق داخلياً.
      options = [
        {'optionText': 'صح', 'isCorrect': _correctTrueFalse == true},
        {'optionText': 'خطأ', 'isCorrect': _correctTrueFalse == false},
      ];
    }

    widget.onAdded({
      'questionText': _textCtrl.text.trim(),
      'questionType': widget.questionType,
      'marks': double.tryParse(_marksCtrl.text) ?? 0,
      'options': options,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.questionType == 'MultipleChoice'
                  ? AppStrings.get(AppStrings.multipleChoice, l)
                  : widget.questionType == 'TrueFalse'
                      ? AppStrings.get(AppStrings.trueFalse, l)
                      : AppStrings.get(AppStrings.essay, l),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkBlue),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _textCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: l == 'ar' ? 'نص السؤال' : 'Question text'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _marksCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l == 'ar' ? 'درجة السؤال' : 'Question mark'),
            ),
            const SizedBox(height: 16),

            if (widget.questionType == 'MultipleChoice') ...[
              Text(
                l == 'ar' ? 'الخيارات (حدد الإجابة الصحيحة):' : 'Options (select the correct one):',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._options.asMap().entries.map((e) => RadioListTile<int>(
                    value: e.key,
                    groupValue: _correctOptionIndex,
                    title: Text(e.value['optionText']),
                    onChanged: (v) => setState(() => _correctOptionIndex = v),
                    activeColor: AppColors.gold,
                    secondary: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.error, size: 18),
                      onPressed: () => setState(() => _options.removeAt(e.key)),
                    ),
                  )),
              if (_options.length < 4)
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _optionCtrl,
                      decoration: InputDecoration(hintText: l == 'ar' ? 'نص الخيار...' : 'Option text...'),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.add, color: AppColors.gold), onPressed: _addOption),
                ]),
            ],

            if (widget.questionType == 'TrueFalse') ...[
              Text(l == 'ar' ? 'الإجابة الصحيحة:' : 'Correct answer:',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                Expanded(
                  child: RadioListTile<bool>(
                    value: true,
                    groupValue: _correctTrueFalse,
                    title: Text('${AppStrings.get(AppStrings.trueLabel, l)} ✓'),
                    onChanged: (v) => setState(() => _correctTrueFalse = v),
                    activeColor: AppColors.success,
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool>(
                    value: false,
                    groupValue: _correctTrueFalse,
                    title: Text('${AppStrings.get(AppStrings.falseLabel, l)} ✗'),
                    onChanged: (v) => setState(() => _correctTrueFalse = v),
                    activeColor: AppColors.error,
                  ),
                ),
              ]),
            ],

            const SizedBox(height: 20),
            PrimaryButton(label: AppStrings.get(AppStrings.addQuestion, l), onPressed: _submit, icon: Icons.add),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// 4) شاشة حل الكويز (للطالب)
// ✅ لا تُعرض النتيجة للطالب بعد التسليم - فقط رسالة تأكيد استلام
// ────────────────────────────────────────────────────────────
class SolveQuizScreen extends StatefulWidget {
  final int quizId;
  final int studentId;
  const SolveQuizScreen({super.key, required this.quizId, required this.studentId});

  @override
  State<SolveQuizScreen> createState() => _SolveQuizScreenState();
}

class _SolveQuizScreenState extends State<SolveQuizScreen> {
  QuizModel? _quiz;
  bool _loading = true;
  final Map<int, String> _answers = {};
  bool _submitting = false;
  bool _autoSubmitted = false;

  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuiz() async {
    try {
      final api = ApiService();
      final r = await api.get('${ApiConstants.quizzes}/${widget.quizId}');
      final quiz = QuizModel.fromJson(r.data);
      setState(() {
        _quiz = quiz;
        _loading = false;
      });

      // ✅ يبدأ العداد فقط إذا كان الكويز نشطاً الآن
      if (quiz.isActive) {
        _remaining = quiz.remainingTime;
        _startTimer();
      }
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  /// ✅ عداد تنازلي حقيقي يتحدّث كل ثانية، ويُسلِّم تلقائياً عند الصفر
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_quiz == null) return;
      final remaining = _quiz!.remainingTime;
      if (!mounted) return;
      setState(() => _remaining = remaining);

      if (remaining == Duration.zero) {
        timer.cancel();
        _autoSubmit();
      }
    });
  }

  /// ✅ تسليم تلقائي عند انتهاء الوقت - يرسل فقط ما أجاب عليه الطالب فعلاً
  /// أي سؤال لم يُحَل لا تُحسب له درجة (يتولى الـ Backend ذلك تلقائياً)
  Future<void> _autoSubmit() async {
    if (_submitting || _autoSubmitted) return;
    _autoSubmitted = true;
    setState(() => _submitting = true);

    final answers = _answers.entries.map((e) => {'questionId': e.key, 'answerText': e.value}).toList();

    final success = await context.read<QuizProvider>().submitQuiz(
          quizId: widget.quizId,
          studentId: widget.studentId,
          answers: answers,
        );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (success) {
      _showTimeUpDialog();
    } else {
      // فشل التسليم التلقائي (مثلاً تم تسليمه يدوياً للتو) - أغلق الشاشة بهدوء
      Navigator.pop(context);
    }
  }

  void _showTimeUpDialog() {
    final l = context.read<LanguageProvider>().locale.languageCode;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.timer_off, color: AppColors.warning),
          const SizedBox(width: 8),
          Text(AppStrings.get(AppStrings.timeUp, l)),
        ]),
        content: Text(
          AppStrings.get(AppStrings.timeUpBody, l),
          style: const TextStyle(fontSize: 14, color: AppColors.darkBlue),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(AppStrings.get(AppStrings.ok, l)),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    if (_quiz == null) return;

    final unanswered =
        _quiz!.questions.where((q) => q.questionType != 'Essay' && !_answers.containsKey(q.id)).toList();

    if (unanswered.isNotEmpty) {
      showKarozSnackbar(context, AppStrings.get(AppStrings.answerAllQuestions, l), isError: true);
      return;
    }

    setState(() => _submitting = true);
    final answers = _answers.entries.map((e) => {'questionId': e.key, 'answerText': e.value}).toList();

    final success = await context.read<QuizProvider>().submitQuiz(
          quizId: widget.quizId,
          studentId: widget.studentId,
          answers: answers,
        );

    setState(() => _submitting = false);

    if (!mounted) return;

    if (success) {
      _autoSubmitted = true;
      _timer?.cancel();
      _showSubmittedDialog();
    } else {
      showKarozSnackbar(
        context,
        context.read<QuizProvider>().error ?? AppStrings.get(AppStrings.error, l),
        isError: true,
      );
    }
  }

  /// ✅ رسالة تأكيد فقط - بدون أي درجة أو نتيجة للطالب
  void _showSubmittedDialog() {
    final l = context.read<LanguageProvider>().locale.languageCode;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.check_circle, color: AppColors.success),
          const SizedBox(width: 8),
          Text(AppStrings.get(AppStrings.quizSubmittedTitle, l)),
        ]),
        content: Text(
          AppStrings.get(AppStrings.quizSubmittedBody, l),
          style: const TextStyle(fontSize: 14, color: AppColors.darkBlue),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(AppStrings.get(AppStrings.ok, l)),
          ),
        ],
      ),
    );
  }

  String _formatCountdown(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    if (_loading) return const Scaffold(body: LoadingWidget());
    if (_quiz == null) {
      return Scaffold(body: Center(child: Text(AppStrings.get(AppStrings.quizNotFound, l))));
    }

    // ✅ لا يُسمح بفتح الكويز قبل بدايته
    if (_quiz!.isNotStarted) {
      return Scaffold(
        appBar: KarozAppBar(title: _quiz!.title),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.hourglass_empty, size: 56, color: AppColors.warning),
              const SizedBox(height: 16),
              Text(
                l == 'ar' ? 'لم يبدأ وقت هذا الكويز بعد' : 'This quiz has not started yet',
                style: const TextStyle(fontSize: 16, color: AppColors.darkBlue, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _formatDateTimeStatic(_quiz!.startAt, l),
                style: const TextStyle(fontSize: 13, color: AppColors.grey),
              ),
            ]),
          ),
        ),
      );
    }

    // ✅ لا يُسمح بفتح الكويز بعد قفله
    if (_quiz!.isClosed) {
      return Scaffold(
        appBar: KarozAppBar(title: _quiz!.title),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.lock_clock, size: 56, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                l == 'ar' ? 'انتهى وقت هذا الكويز وتم قفله' : 'This quiz has ended and is now locked',
                style: const TextStyle(fontSize: 16, color: AppColors.darkBlue, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ]),
          ),
        ),
      );
    }

    final isUrgent = _remaining.inMinutes < 5;

    return Scaffold(
      appBar: KarozAppBar(title: _quiz!.title),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(gradient: AppGradients.primaryGradient),
            child: Column(children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _InfoChip(label: AppStrings.get(AppStrings.subject, l), value: _quiz!.subjectName),
                  _InfoChip(label: AppStrings.get(AppStrings.totalMark, l), value: '${_quiz!.totalMark}'),
                  _InfoChip(label: AppStrings.get(AppStrings.questionsCount, l), value: '${_quiz!.questions.length}'),
                ],
              ),
              const SizedBox(height: 12),
              // ✅ شريط العداد التنازلي الحقيقي
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: (isUrgent ? AppColors.error : AppColors.gold).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isUrgent ? AppColors.error : AppColors.gold),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.timer_outlined, size: 16, color: isUrgent ? AppColors.error : AppColors.gold),
                  const SizedBox(width: 6),
                  Text(
                    '${AppStrings.get(AppStrings.timeRemaining, l)}: ${_formatCountdown(_remaining)}',
                    style: TextStyle(
                      color: isUrgent ? AppColors.error : AppColors.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _quiz!.questions.length,
              itemBuilder: (_, i) {
                final q = _quiz!.questions[i];
                return _QuestionCard(
                  question: q,
                  index: i + 1,
                  selectedAnswer: _answers[q.id],
                  onAnswered: (ans) => setState(() => _answers[q.id] = ans),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: PrimaryButton(
              label: AppStrings.get(AppStrings.submitQuizBtn, l),
              isLoading: _submitting,
              onPressed: _submit,
              icon: Icons.send,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTimeStatic(DateTime dt, String l) {
    final twoDigits = (int n) => n.toString().padLeft(2, '0');
    final datePart = '${twoDigits(dt.day)}/${twoDigits(dt.month)}/${dt.year}';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? (l == 'ar' ? 'م' : 'PM') : (l == 'ar' ? 'ص' : 'AM');
    final timePart = '${twoDigits(hour12)}:${twoDigits(dt.minute)} $period';
    return '$datePart  •  $timePart';
  }
}

class _InfoChip extends StatelessWidget {
  final String label, value;
  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: AppColors.offWhite, fontSize: 11)),
      ]);

}

class _QuestionCard extends StatelessWidget {
  final QuestionModel question;
  final int index;
  final String? selectedAnswer;
  final Function(String) onAnswered;

  const _QuestionCard({
    required this.question,
    required this.index,
    required this.selectedAnswer,
    required this.onAnswered,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.darkBlue, borderRadius: BorderRadius.circular(8)),
                child: Text('$index', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(question.typeLabel(l), style: const TextStyle(fontSize: 11)),
                backgroundColor: AppColors.lightGold.withOpacity(0.2),
                padding: EdgeInsets.zero,
              ),
              const Spacer(),
              Text('${question.marks} ${AppStrings.get(AppStrings.mark, l)}',
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 12),
            Text(question.questionText,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.darkBlue)),
            const SizedBox(height: 12),

            if (question.questionType == 'MultipleChoice')
              ...question.options.map((opt) => RadioListTile<String>(
                    value: opt.optionText,
                    groupValue: selectedAnswer,
                    title: Text(opt.optionText),
                    onChanged: (v) => onAnswered(v!),
                    activeColor: AppColors.gold,
                    dense: true,
                  )),

            if (question.questionType == 'TrueFalse')
              Row(children: [
                Expanded(
                  child: _TFButton(
                    label: '${AppStrings.get(AppStrings.trueLabel, l)} ✓',
                    isSelected: selectedAnswer == 'صح',
                    color: AppColors.success,
                    onTap: () => onAnswered('صح'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TFButton(
                    label: '${AppStrings.get(AppStrings.falseLabel, l)} ✗',
                    isSelected: selectedAnswer == 'خطأ',
                    color: AppColors.error,
                    onTap: () => onAnswered('خطأ'),
                  ),
                ),
              ]),

            if (question.questionType == 'Essay')
              TextField(
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: AppStrings.get(AppStrings.writeYourAnswer, l),
                  border: const OutlineInputBorder(),
                ),
                onChanged: onAnswered,
              ),
          ],
        ),
      ),
    );
  }
}

class _TFButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  const _TFButton({required this.label, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(color: isSelected ? Colors.white : color, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
      );
}
