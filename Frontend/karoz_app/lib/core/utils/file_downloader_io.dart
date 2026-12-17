// ============================================================
// core/utils/file_downloader_io.dart
// تنفيذ خاص بالموبايل وسطح المكتب - يُستورد تلقائياً على Android/iOS/Windows
// يحفظ الملف في مساحة التخزين المؤقتة ثم يفتحه بالتطبيق الافتراضي (Excel/Sheets)
// ============================================================

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

Future<void> saveAndOpenFile(List<int> bytes, String fileName) async {
  // مجلد مؤقت متاح دائماً بدون أذونات تخزين خاصة
  final dir = await getTemporaryDirectory();
  final filePath = '${dir.path}/$fileName';

  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);

  // يفتح الملف بأي تطبيق مثبَّت يدعم xlsx (Excel, Google Sheets, WPS...)
  await OpenFilex.open(filePath);
}
