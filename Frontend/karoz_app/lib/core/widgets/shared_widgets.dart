// ============================================================
// core/widgets/shared_widgets.dart - نسخة نهائية مصححة
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/language_provider.dart';

// ─── زر رئيسي ──────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String      label;
  final VoidCallback? onPressed;
  final bool        isLoading;
  final IconData?   icon;
  final double?     width;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  width ?? double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(
                color: AppColors.darkBlue, strokeWidth: 2.5))
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}

// ─── Loading ────────────────────────────────────────────────
class LoadingWidget extends StatelessWidget {
  final String? message;
  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const CircularProgressIndicator(color: AppColors.gold, strokeWidth: 3),
      if (message != null) ...[
        const SizedBox(height: 16),
        Text(message!, style: const TextStyle(color: AppColors.grey)),
      ],
    ]),
  );
}

// ─── Error Widget ───────────────────────────────────────────
class KarozErrorWidget extends StatelessWidget {
  final String     message;
  final VoidCallback? onRetry;

  const KarozErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = context.read<LanguageProvider>().locale.languageCode;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 56),
          const SizedBox(height: 14),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error, fontSize: 14)),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            PrimaryButton(
                label: l == 'ar' ? 'إعادة المحاولة' : 'Retry', onPressed: onRetry, width: 160),
          ],
        ]),
      ),
    );
  }
}

// ─── KarozAppBar ────────────────────────────────────────────
class KarozAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String       title;
  final List<Widget>? actions;
  final bool         showBack;

  const KarozAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    automaticallyImplyLeading: showBack,
    actions: actions,
    flexibleSpace: Container(
      decoration: const BoxDecoration(gradient: AppGradients.primaryGradient),
    ),
  );
}

// ─── StatCard ───────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String  title, value;
  final IconData icon;
  final Color   color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const Spacer(),
          Text(value, style: TextStyle(
              fontSize: 26, fontWeight: FontWeight.bold, color: color)),
        ]),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(
            fontSize: 12, color: AppColors.grey, fontWeight: FontWeight.w500)),
      ]),
    ),
  );
}

// ─── Delete Dialog ──────────────────────────────────────────
/// ✅ ثنائية اللغة - تقرأ اللغة الحالية من LanguageProvider
Future<bool?> showDeleteDialog(BuildContext context, String name) {
  final l = context.read<LanguageProvider>().locale.languageCode;
  return showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(l == 'ar' ? 'تأكيد الحذف' : 'Confirm Delete'),
      content: Text(l == 'ar' ? 'هل تريد حذف "$name" نهائياً؟' : 'Delete "$name" permanently?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l == 'ar' ? 'إلغاء' : 'Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l == 'ar' ? 'حذف' : 'Delete', style: const TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

// ─── Snackbar ───────────────────────────────────────────────
void showKarozSnackbar(BuildContext context, String message,
    {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message),
    backgroundColor: isError ? AppColors.error : AppColors.success,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(12),
  ));
}
