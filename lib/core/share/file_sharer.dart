import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a file to the user. On a computer (Windows, macOS, Linux) that is a
/// "Save as" window, so they can pick a folder such as the Desktop. On iPad,
/// iPhone and Android it is the system share sheet (WhatsApp, email, Drive,
/// Files, ...). In a browser without file sharing (most desktop browsers) the
/// file is downloaded instead.
///
/// The result is dismissed when the user cancels; after a save, its raw
/// value is the path of the saved file.
abstract final class FileSharer {
  static bool get savesToFolder =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  static Future<ShareResult> shareBytes(
    BuildContext context,
    Uint8List bytes, {
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    if (savesToFolder) return _saveAs(bytes, fileName, mimeType, subject);
    final origin = _originOf(context);
    final XFile file;
    if (kIsWeb) {
      file = XFile.fromData(bytes, name: fileName, mimeType: mimeType);
    } else {
      final dir = await getTemporaryDirectory();
      final path = p.join(dir.path, fileName);
      await File(path).writeAsBytes(bytes, flush: true);
      file = XFile(path, mimeType: mimeType);
    }
    return _share(file, fileName, subject, origin);
  }

  static Future<ShareResult> _saveAs(
    Uint8List bytes,
    String fileName,
    String mimeType,
    String? title,
  ) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      dialogTitle: title,
    );
    if (uri == null) return const ShareResult('', ShareResultStatus.dismissed);
    final path = uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
    return ShareResult(path, ShareResultStatus.success);
  }

  static Future<ShareResult> _share(
    XFile file,
    String fileName,
    String? subject,
    Rect? origin,
  ) async {
    final params = ShareParams(
      files: [file],
      fileNameOverrides: kIsWeb ? [fileName] : null,
      subject: subject,
      title: subject,
      sharePositionOrigin: origin,
    );
    if (!kIsWeb) return SharePlus.instance.share(params);
    try {
      final result = await SharePlus.instance.share(params);
      if (result.status != ShareResultStatus.unavailable) return result;
    } catch (_) {
      // Browser cannot share files: fall through to a download.
    }
    await file.saveTo(fileName);
    return const ShareResult('download', ShareResultStatus.success);
  }

  /// On iPad the share sheet is a popover and needs an anchor, otherwise
  /// sharing fails. Anchor it to the middle of the calling screen.
  static Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    return Rect.fromCenter(center: center, width: 1, height: 1);
  }

  /// "Café de Hoek" -> "Caf_de_Hoek", safe for file names.
  static String safeName(String s) {
    final cleaned = s.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return cleaned.isEmpty ? 'export' : cleaned;
  }
}
