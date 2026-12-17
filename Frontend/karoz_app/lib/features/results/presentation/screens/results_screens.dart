// ============================================================
// features/results/presentation/screens/results_screens.dart
// شاشات النتائج والترفيع - للأدمن فقط - ثنائية اللغة بالكامل
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/excel_export_helper.dart';

// ────────────────────────────────────────────────────────────
// 1) شاشة تقرير الترم الأول (مع قرار الأدمن)
// ────────────────────────────────────────────────────────────
class Term1ReportScreen extends StatefulWidget {
  final int studentId;
  final int termId;

  const Term1ReportScreen({super.key, required this.studentId, required this.termId});

  @override
  State<Term1ReportScreen> createState() => _Term1ReportScreenState();
}

class _Term1ReportScreenState extends State<Term1ReportScreen> {
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultsProvider>().loadTermResult(widget.studentId, widget.termId);
    });
  }

  /// ✅ يفتح خيارات تصدير تقرير المرحلة كاملة (وليس طالباً واحداً) كملف Excel
  /// الأدمن: مرحلة الطالب الحالي فقط - السوبر أدمن: يختار المرحلة أو كل المراحل
  Future<void> _exportToExcel() async {
    setState(() => _exporting = true);
    try {
      final student = await ApiService().get(
        ApiConstants.studentById(widget.studentId),
      );
      final levelId = student.data['levelId'] as int;
      final levelName = student.data['levelName'] as String? ?? '';

      if (mounted) {
        await ExcelExportHelper.showExportDialog(context, levelId: levelId, levelName: levelName);
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showDecisionDialog(TermResultModel result) {
    final l = context.read<LanguageProvider>().locale.languageCode;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.admin_panel_settings, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${AppStrings.get(AppStrings.term1Report, l)} - ${result.studentName}',
                overflow: TextOverflow.ellipsis),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${AppStrings.get(AppStrings.totalScoreLabel, l)}: ${result.totalScore}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(AppStrings.get(AppStrings.chooseDecision, l), style: const TextStyle(color: AppColors.grey)),
            const SizedBox(height: 12),
            _DecisionButton(
              label: AppStrings.get(AppStrings.decisionFailedTitle, l),
              subtitle: AppStrings.get(AppStrings.decisionFailedSub, l),
              icon: Icons.delete_forever,
              color: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                _confirmDecision('Failed', result.studentName,
                    AppStrings.get(AppStrings.deleteStudentConfirm, l).replaceAll('%s', result.studentName));
              },
            ),
            const SizedBox(height: 8),
            _DecisionButton(
              label: AppStrings.get(AppStrings.decisionRepeatTerm1Title, l),
              subtitle: AppStrings.get(AppStrings.decisionRepeatTerm1Sub, l),
              icon: Icons.refresh,
              color: AppColors.warning,
              onTap: () {
                Navigator.pop(context);
                _confirmDecision('Repeated', result.studentName, AppStrings.get(AppStrings.repeatTerm1Confirm, l));
              },
            ),
            const SizedBox(height: 8),
            _DecisionButton(
              label: AppStrings.get(AppStrings.decisionContinueTitle, l),
              subtitle: AppStrings.get(AppStrings.decisionContinueSub, l),
              icon: Icons.arrow_forward_ios,
              color: AppColors.success,
              onTap: () {
                Navigator.pop(context);
                _confirmDecision('Continued', result.studentName, AppStrings.get(AppStrings.continueConfirm, l));
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.get(AppStrings.cancel, l))),
        ],
      ),
    );
  }

  Future<void> _confirmDecision(String decision, String name, String msg) async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get(AppStrings.confirmDecision, l)),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.get(AppStrings.cancel, l))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: decision == 'Failed'
                  ? AppColors.error
                  : decision == 'Repeated'
                      ? AppColors.warning
                      : AppColors.success,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.get(AppStrings.confirm, l), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<ResultsProvider>().promoteTerm1(widget.studentId, decision);
      if (mounted) {
        final msg = context.read<ResultsProvider>().message ?? '';
        showKarozSnackbar(context, msg, isError: !success);
        if (success) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(title: AppStrings.get(AppStrings.term1Report, l)),
      body: Consumer<ResultsProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.error != null) {
            return KarozErrorWidget(
              message: provider.error!,
              onRetry: () => provider.loadTermResult(widget.studentId, widget.termId),
            );
          }
          final result = provider.termResult;
          if (result == null) {
            return Center(child: Text(AppStrings.get(AppStrings.noResultsData, l)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _StudentResultHeader(
                  studentName: result.studentName,
                  levelName: result.levelName,
                  termLabel: AppStrings.get(AppStrings.firstTerm, l),
                  totalScore: result.totalScore,
                ),
                const SizedBox(height: 20),
                _QuizScoresTable(quizScores: result.quizScores),
                const SizedBox(height: 24),

                // ✅ تصدير تقرير الترم الأول إلى Excel قبل اتخاذ القرار
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: _exporting
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.success),
                          )
                        : const Icon(Icons.file_download_outlined, color: AppColors.success),
                    label: Text(
                      l == 'ar' ? 'تصدير النتيجة إلى Excel' : 'Export Result to Excel',
                      style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.success, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _exporting ? null : _exportToExcel,
                  ),
                ),
                const SizedBox(height: 10),

                Consumer<ResultsProvider>(
                  builder: (_, p, __) => PrimaryButton(
                    label: AppStrings.get(AppStrings.takeDecision, l),
                    icon: Icons.gavel,
                    isLoading: p.isLoading,
                    onPressed: () => _showDecisionDialog(result),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// 2) شاشة تقرير الترم الثاني
// ────────────────────────────────────────────────────────────
class Term2ReportScreen extends StatefulWidget {
  final int studentId;
  final int termId;

  const Term2ReportScreen({super.key, required this.studentId, required this.termId});

  @override
  State<Term2ReportScreen> createState() => _Term2ReportScreenState();
}

class _Term2ReportScreenState extends State<Term2ReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultsProvider>().loadTermResult(widget.studentId, widget.termId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(title: AppStrings.get(AppStrings.term2Report, l)),
      body: Consumer<ResultsProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.error != null) {
            return KarozErrorWidget(
              message: provider.error!,
              onRetry: () => provider.loadTermResult(widget.studentId, widget.termId),
            );
          }
          final result = provider.termResult;
          if (result == null) {
            return Center(child: Text(AppStrings.get(AppStrings.noResultsData, l)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _StudentResultHeader(
                  studentName: result.studentName,
                  levelName: result.levelName,
                  termLabel: AppStrings.get(AppStrings.secondTerm, l),
                  totalScore: result.totalScore,
                ),
                const SizedBox(height: 20),
                _QuizScoresTable(quizScores: result.quizScores),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.summarize, color: AppColors.darkBlue),
                  label: Text(AppStrings.get(AppStrings.viewYearReport, l),
                      style: const TextStyle(color: AppColors.darkBlue)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.darkBlue),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/year-result',
                    arguments: {'studentId': widget.studentId, 'levelId': result.levelId},
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// 3) شاشة التقرير النهائي للسنة (مع قرار الأدمن)
// ────────────────────────────────────────────────────────────
class YearResultScreen extends StatefulWidget {
  final int studentId;
  final int levelId;

  const YearResultScreen({super.key, required this.studentId, required this.levelId});

  @override
  State<YearResultScreen> createState() => _YearResultScreenState();
}

class _YearResultScreenState extends State<YearResultScreen> {
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultsProvider>().loadYearResult(widget.studentId, widget.levelId);
    });
  }

  /// ✅ يفتح خيارات تصدير تقرير المرحلة كاملة كملف Excel
  /// الأدمن: مرحلة هذا الطالب فقط - السوبر أدمن: يختار المرحلة أو كل المراحل
  Future<void> _exportToExcel() async {
    setState(() => _exporting = true);
    try {
      final levelName = context.read<ResultsProvider>().yearResult?.levelName ?? '';
      await ExcelExportHelper.showExportDialog(context, levelId: widget.levelId, levelName: levelName);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showFinalDecisionDialog(YearResultModel result) {
    final l = context.read<LanguageProvider>().locale.languageCode;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.gavel, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${AppStrings.get(AppStrings.takeFinalDecision, l)} - ${result.studentName}',
                overflow: TextOverflow.ellipsis),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.darkBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(children: [
                _ScoreRow(AppStrings.get(AppStrings.firstTerm, l), result.term1Score),
                _ScoreRow(AppStrings.get(AppStrings.secondTerm, l), result.term2Score),
                const Divider(),
                _ScoreRow(AppStrings.get(AppStrings.finalTotalLabel, l), result.finalScore, isBold: true),
              ]),
            ),
            const SizedBox(height: 16),
            Text(AppStrings.get(AppStrings.chooseFinalDecision, l), style: const TextStyle(color: AppColors.grey)),
            const SizedBox(height: 12),
            _DecisionButton(
              label: AppStrings.get(AppStrings.decisionPassedTitle, l),
              subtitle: AppStrings.get(AppStrings.decisionPassedSub, l),
              icon: Icons.emoji_events,
              color: AppColors.success,
              onTap: () {
                Navigator.pop(context);
                _confirmFinalDecision('Passed');
              },
            ),
            const SizedBox(height: 8),
            _DecisionButton(
              label: AppStrings.get(AppStrings.decisionRepeatYearTitle, l),
              subtitle: AppStrings.get(AppStrings.decisionRepeatYearSub, l),
              icon: Icons.refresh,
              color: AppColors.warning,
              onTap: () {
                Navigator.pop(context);
                _confirmFinalDecision('Repeated');
              },
            ),
            const SizedBox(height: 8),
            _DecisionButton(
              label: AppStrings.get(AppStrings.decisionFailedTitle, l),
              subtitle: AppStrings.get(AppStrings.decisionFailedSub, l),
              icon: Icons.delete_forever,
              color: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                _confirmFinalDecision('Failed');
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.get(AppStrings.cancel, l))),
        ],
      ),
    );
  }

  Future<void> _confirmFinalDecision(String decision) async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    final labels = {
      'Passed': l == 'ar' ? 'ناجح - سينتقل للمرحلة التالية' : 'Passed - will move to the next level',
      'Repeated': l == 'ar' ? 'إعادة - سيُعاد لنفس المرحلة' : 'Repeat - will repeat the same level',
      'Failed': l == 'ar' ? 'راسب - سيُحذف نهائياً' : 'Failed - will be permanently deleted',
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get(AppStrings.confirmFinalDecision, l)),
        content: Text(labels[decision] ?? ''),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.get(AppStrings.cancel, l))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  decision == 'Passed' ? AppColors.success : decision == 'Repeated' ? AppColors.warning : AppColors.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.get(AppStrings.confirm, l), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<ResultsProvider>().promoteTerm2(widget.studentId, decision);
      if (mounted) {
        showKarozSnackbar(
          context,
          context.read<ResultsProvider>().message ??
              (success ? AppStrings.get(AppStrings.decisionExecuted, l) : AppStrings.get(AppStrings.decisionFailedExec, l)),
          isError: !success,
        );
        if (success) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(title: AppStrings.get(AppStrings.yearReport, l)),
      body: Consumer<ResultsProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.error != null) return KarozErrorWidget(message: provider.error!);
          final result = provider.yearResult;
          if (result == null) {
            return Center(child: Text(AppStrings.get(AppStrings.noResultsData, l)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(children: [
                    const Icon(Icons.school, color: AppColors.gold, size: 48),
                    const SizedBox(height: 12),
                    Text(result.studentName,
                        style: const TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(result.levelName, style: const TextStyle(color: AppColors.lightGold, fontSize: 14)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _BigScore(label: AppStrings.get(AppStrings.firstTerm, l), score: result.term1Score),
                        Container(width: 1, height: 50, color: AppColors.gold.withOpacity(0.3)),
                        _BigScore(label: AppStrings.get(AppStrings.secondTerm, l), score: result.term2Score),
                        Container(width: 1, height: 50, color: AppColors.gold.withOpacity(0.3)),
                        _BigScore(
                            label: AppStrings.get(AppStrings.totalLabel, l), score: result.finalScore, highlight: true),
                      ],
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                if (result.finalDecision != 'Pending')
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _decisionColor(result.finalDecision).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _decisionColor(result.finalDecision), width: 1.5),
                    ),
                    child: Row(children: [
                      Icon(_decisionIcon(result.finalDecision), color: _decisionColor(result.finalDecision)),
                      const SizedBox(width: 12),
                      Text(_decisionLabel(result.finalDecision, l),
                          style: TextStyle(
                              color: _decisionColor(result.finalDecision), fontWeight: FontWeight.bold, fontSize: 16)),
                    ]),
                  ),
                if (result.finalDecision == 'Pending') ...[
                  const SizedBox(height: 8),

                  // ✅ تصدير تقرير النتيجة الكامل إلى Excel قبل اتخاذ القرار
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      icon: _exporting
                          ? const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.success),
                            )
                          : const Icon(Icons.file_download_outlined, color: AppColors.success),
                      label: Text(
                        l == 'ar' ? 'تصدير النتيجة إلى Excel' : 'Export Result to Excel',
                        style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.success, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _exporting ? null : _exportToExcel,
                    ),
                  ),
                  const SizedBox(height: 10),

                  PrimaryButton(
                    label: AppStrings.get(AppStrings.takeFinalDecision, l),
                    icon: Icons.gavel,
                    onPressed: () => _showFinalDecisionDialog(result),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Color _decisionColor(String d) {
    switch (d) {
      case 'Passed':
        return AppColors.success;
      case 'Repeated':
        return AppColors.warning;
      case 'Failed':
        return AppColors.error;
      default:
        return AppColors.grey;
    }
  }

  IconData _decisionIcon(String d) {
    switch (d) {
      case 'Passed':
        return Icons.emoji_events;
      case 'Repeated':
        return Icons.refresh;
      case 'Failed':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _decisionLabel(String d, String l) {
    switch (d) {
      case 'Passed':
        return AppStrings.get(AppStrings.statusPassedPromoted, l);
      case 'Repeated':
        return AppStrings.get(AppStrings.decisionRepeatYearTitle, l);
      case 'Failed':
        return AppStrings.get(AppStrings.decisionFailedTitle, l);
      default:
        return AppStrings.get(AppStrings.statusAwaiting, l);
    }
  }
}

// ────────────────────────────────────────────────────────────
// Shared Widgets for Results
// ────────────────────────────────────────────────────────────

class _StudentResultHeader extends StatelessWidget {
  final String studentName, levelName, termLabel;
  final double totalScore;

  const _StudentResultHeader({
    required this.studentName,
    required this.levelName,
    required this.termLabel,
    required this.totalScore,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: AppGradients.primaryGradient, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        CircleAvatar(
          backgroundColor: AppColors.gold.withOpacity(0.2),
          radius: 36,
          child: Text(
            studentName.isNotEmpty ? studentName[0] : '؟',
            style: const TextStyle(color: AppColors.gold, fontSize: 30, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        Text(studentName, style: const TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text('$levelName • $termLabel', style: const TextStyle(color: AppColors.lightGold, fontSize: 13)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(30)),
          child: Text(
            '${AppStrings.get(AppStrings.totalScoreLabel, l)}: $totalScore',
            style: const TextStyle(color: AppColors.darkBlue, fontWeight: FontWeight.bold, fontSize: 17),
          ),
        ),
      ]),
    );
  }
}

class _QuizScoresTable extends StatelessWidget {
  final List<QuizScoreModel> quizScores;
  const _QuizScoresTable({required this.quizScores});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    if (quizScores.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
              child: Text(AppStrings.get(AppStrings.noQuizzesInTerm, l), style: const TextStyle(color: AppColors.grey))),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.get(AppStrings.quizDetails, l),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkBlue)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: AppColors.darkBlue, borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                Expanded(
                  flex: 3,
                  child: Text(AppStrings.get(AppStrings.subjectQuizCol, l),
                      style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                Text(AppStrings.get(AppStrings.scoreCol, l),
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(width: 8),
                Text(AppStrings.get(AppStrings.outOfCol, l),
                    style: const TextStyle(color: AppColors.lightGold, fontSize: 11)),
              ]),
            ),
            const SizedBox(height: 8),
            ...quizScores.map((q) {
              final percentage = q.maxScore > 0 ? (q.score / q.maxScore) : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  Row(children: [
                    Expanded(
                      flex: 3,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(q.subjectName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        Text(q.quizTitle,
                            style: const TextStyle(fontSize: 11, color: AppColors.grey), overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                    Text('${q.score}',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: percentage >= 0.5 ? AppColors.success : AppColors.error)),
                    Text(' / ${q.maxScore}', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage.clamp(0.0, 1.0),
                      backgroundColor: AppColors.lightGrey,
                      color: percentage >= 0.5 ? AppColors.success : AppColors.error,
                      minHeight: 6,
                    ),
                  ),
                ]),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _DecisionButton extends StatelessWidget {
  final String label, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DecisionButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.05),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15)),
              Text(subtitle, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            ]),
          ),
          Icon(Icons.arrow_forward_ios, color: color, size: 16),
        ]),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final double score;
  final bool isBold;

  const _ScoreRow(this.label, this.score, {this.isBold = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 15 : 13)),
            Text('$score',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isBold ? 18 : 14,
                    color: isBold ? AppColors.gold : AppColors.darkBlue)),
          ],
        ),
      );
}

class _BigScore extends StatelessWidget {
  final String label;
  final double score;
  final bool highlight;

  const _BigScore({required this.label, required this.score, this.highlight = false});

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(
          '$score',
          style: TextStyle(
            color: highlight ? AppColors.gold : AppColors.white,
            fontSize: highlight ? 28 : 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: const TextStyle(color: AppColors.offWhite, fontSize: 11)),
      ]);
}
