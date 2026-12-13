import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes a file to the app's temp folder and opens the Android share
/// sheet (WhatsApp, email, Drive, ...).
abstract final class FileSharer {
  static Future<ShareResult> shareBytes(
    List<int> bytes, {
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return shareFile(file, mimeType: mimeType, subject: subject);
  }

  static Future<ShareResult> shareFile(
    File file, {
    required String mimeType,
    String? subject,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      subject: subject,
      title: subject,
    ),
  );

  /// "Toko Frederik" -> "Toko_Frederik", safe for file names.
  static String safeName(String s) {
    final cleaned = s.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return cleaned.isEmpty ? 'export' : cleaned;
  }
}
