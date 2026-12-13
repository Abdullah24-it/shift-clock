import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes a file to the app's temp folder and opens the system share sheet
/// (WhatsApp, email, Drive, Files, ...).
abstract final class FileSharer {
  static Future<ShareResult> shareBytes(
    BuildContext context,
    List<int> bytes, {
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    final origin = _originOf(context);
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return _share(file, mimeType, subject, origin);
  }

  static Future<ShareResult> shareFile(
    BuildContext context,
    File file, {
    required String mimeType,
    String? subject,
  }) => _share(file, mimeType, subject, _originOf(context));

  static Future<ShareResult> _share(
    File file,
    String mimeType,
    String? subject,
    Rect? origin,
  ) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      subject: subject,
      title: subject,
      sharePositionOrigin: origin,
    ),
  );

  /// On iPad the share sheet is a popover and needs an anchor, otherwise
  /// sharing fails. Anchor it to the middle of the calling screen.
  static Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    return Rect.fromCenter(center: center, width: 1, height: 1);
  }

  /// "Toko Frederik" -> "Toko_Frederik", safe for file names.
  static String safeName(String s) {
    final cleaned = s.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return cleaned.isEmpty ? 'export' : cleaned;
  }
}
