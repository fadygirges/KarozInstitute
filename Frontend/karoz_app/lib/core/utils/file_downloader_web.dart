// ============================================================
// core/utils/file_downloader_web.dart
// تنفيذ خاص بالويب فقط - يُستورد تلقائياً عند البناء لمتصفح الويب
// ============================================================

import 'dart:html' as html;

/// يُنشئ Blob من الـ bytes ويُحفِّز تحميله مباشرة باسم الملف المحدّد.
Future<void> saveAndOpenFile(List<int> bytes, String fileName) async {
  final blob = html.Blob(
    [bytes],
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);
}
