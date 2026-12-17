// ============================================================
// core/utils/excel_export_helper.dart
// منطق مشترك لتصدير تقارير النتائج كملف Excel
// الأدمن: يصدّر مرحلته فقط
// السوبر أدمن: يصدّر مرحلة واحدة أو كل المراحل الخمس معاً
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../providers/language_provider.dart';
import '../utils/api_service.dart';
import '../constants/api_constants.dart';
import '../utils/file_downloader.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class ExcelExportHelper {
  /// يصدّر تقرير مرحلة واحدة (الأدمن يستخدم مرحلته، السوبر أدمن يحدد أي مرحلة)
  static Future<void> exportLevel(
    BuildContext context, {
    required int levelId,
    required String levelName,
  }) async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    try {
      final bytes = await ApiService().getBytes(
        ApiConstants.levelResultsExport(levelId),
      );
      final safeName = levelName.replaceAll(' ', '_');
      downloadFileWeb(bytes, 'تقرير_نتائج_$safeName.xlsx');

      if (context.mounted) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'تم تحميل تقرير المرحلة بنجاح ✓' : 'Level report downloaded successfully ✓',
        );
      }
    } catch (e) {
      if (context.mounted) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'فشل تحميل التقرير' : 'Failed to download the report',
          isError: true,
        );
      }
      rethrow;
    }
  }

  /// يصدّر تقرير كل المراحل الخمس معاً في ملف واحد - للسوبر أدمن فقط
  static Future<void> exportFullInstitute(BuildContext context) async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    try {
      final bytes = await ApiService().getBytes(ApiConstants.fullInstituteExport);
      downloadFileWeb(bytes, 'تقرير_نتائج_جميع_المراحل.xlsx');

      if (context.mounted) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'تم تحميل تقرير كل المراحل بنجاح ✓' : 'Full institute report downloaded successfully ✓',
        );
      }
    } catch (e) {
      if (context.mounted) {
        showKarozSnackbar(
          context,
          l == 'ar' ? 'فشل تحميل التقرير' : 'Failed to download the report',
          isError: true,
        );
      }
      rethrow;
    }
  }

  /// يفتح حواراً يسأل السوبر أدمن: تصدير هذه المرحلة فقط، أم كل المراحل معاً؟
  /// الأدمن العادي لا يرى هذا الحوار - يُصدَّر مرحلته مباشرة بدون سؤال
  static Future<void> showExportDialog(
    BuildContext context, {
    required int levelId,
    required String levelName,
  }) async {
    final auth = context.read<AuthProvider>();
    final l = context.read<LanguageProvider>().locale.languageCode;

    // الأدمن العادي: تصدير مرحلته مباشرة بدون خيارات
    if (!auth.isSuperAdmin) {
      await exportLevel(context, levelId: levelId, levelName: levelName);
      return;
    }

    // السوبر أدمن: يختار بين هذه المرحلة أو كل المراحل
    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.file_download_outlined, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l == 'ar' ? 'تصدير تقرير النتائج' : 'Export Results Report',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l == 'ar' ? 'اختر نطاق التصدير:' : 'Choose export scope:',
              style: const TextStyle(color: AppColors.grey, fontSize: 13),
            ),
            const SizedBox(height: 14),

            // خيار: هذه المرحلة فقط
            _ExportOptionButton(
              icon: Icons.layers_outlined,
              label: l == 'ar' ? 'هذه المرحلة فقط ($levelName)' : 'This level only ($levelName)',
              onTap: () async {
                Navigator.pop(context);
                await exportLevel(context, levelId: levelId, levelName: levelName);
              },
            ),
            const SizedBox(height: 10),

            // خيار: كل المراحل الخمس معاً
            _ExportOptionButton(
              icon: Icons.apps_outlined,
              label: l == 'ar' ? 'كل المراحل الخمس معاً (ملف واحد)' : 'All 5 levels together (one file)',
              color: AppColors.gold,
              onTap: () async {
                Navigator.pop(context);
                await exportFullInstitute(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l == 'ar' ? 'إلغاء' : 'Cancel'),
          ),
        ],
      ),
    );
  }
}

class _ExportOptionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ExportOptionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.success,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.06),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          Icon(Icons.arrow_forward_ios, color: color, size: 14),
        ]),
      ),
    );
  }
}
