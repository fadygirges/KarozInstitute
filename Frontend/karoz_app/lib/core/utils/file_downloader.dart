// ============================================================
// core/utils/file_downloader.dart
// تحميل ملف ثنائي (Excel) - يعمل على الويب والموبايل وسطح المكتب
//
// يستخدم Conditional Imports: يختار Dart تلقائياً وقت البناء
// أي ملف يستورده حسب المنصة المستهدفة:
// - على الويب  → file_downloader_web.dart   (يستخدم dart:html)
// - غير ذلك    → file_downloader_io.dart    (يحفظ الملف ويفتحه)
// ============================================================

import 'file_downloader_io.dart'
    if (dart.library.html) 'file_downloader_web.dart' as platform;

/// يحمّل/يحفظ الملف بالطريقة المناسبة لكل منصة، ثم يُحفِّز فتحه أو تنزيله.
/// [bytes] محتوى الملف، [fileName] الاسم المقترح بصيغة .xlsx
Future<void> downloadFileWeb(List<int> bytes, String fileName) =>
    platform.saveAndOpenFile(bytes, fileName);
