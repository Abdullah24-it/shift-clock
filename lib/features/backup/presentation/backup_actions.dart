import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/format/time_format.dart';
import '../../../core/providers.dart';
import '../../../core/share/file_sharer.dart';
import '../../../core/time/amsterdam.dart';
import '../../../l10n/app_localizations.dart';
import '../data/backup_service.dart';

/// The admin is reminded when the last backup is older than this.
const backupReminderAfter = Duration(days: 30);

/// Creates a backup file and opens the share sheet (Drive, email, ...).
Future<void> makeBackup(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final now = ref.read(clockProvider).nowUtc();
  final local = Amsterdam.toLocal(now);
  String two(int v) => v.toString().padLeft(2, '0');
  final name =
      'toko_frederik_backup_${local.year}-${two(local.month)}-${two(local.day)}'
      '_${two(local.hour)}${two(local.minute)}.sqlite';
  try {
    final dir = await getTemporaryDirectory();
    final file = await BackupService(ref.read(databaseProvider))
        .writeBackup(File(p.join(dir.path, name)));
    if (!context.mounted) return;
    final result = await FileSharer.shareFile(
      context,
      file,
      mimeType: 'application/octet-stream',
      subject: name,
    );
    if (result.status != ShareResultStatus.dismissed) {
      await ref.read(settingsRepositoryProvider).markBackedUp(now);
      messenger.showSnackBar(SnackBar(content: Text(l.backupDone)));
    }
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(l.backupFailed('$e'))));
  }
}

/// Picks a backup file, checks it and stages it. The app then closes (on
/// iOS: the owner closes it) and uses the restored data on the next start.
Future<void> restoreBackup(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final files = await FilePicker.pickFiles();
  if (files.isEmpty || !context.mounted) return;

  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.warning_amber, size: 40),
      title: Text(l.restoreConfirmTitle),
      content: Text(l.restoreConfirmBody(files.first.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.restoreConfirm),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;

  try {
    await BackupService.stageRestore(await files.first.readAsBytes());
  } on RestoreException {
    messenger.showSnackBar(SnackBar(content: Text(l.restoreInvalid)));
    return;
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      title: Text(l.restoreReadyTitle),
      // iOS does not let an app close itself, so the owner closes it.
      content: Text(Platform.isIOS ? l.restoreReadyBodyIos : l.restoreReadyBody),
      actions: [
        FilledButton(
          onPressed: Platform.isIOS
              ? () => Navigator.pop(c)
              : () => SystemNavigator.pop(),
          child: Text(Platform.isIOS ? l.restoreReadyOk : l.restoreCloseApp),
        ),
      ],
    ),
  );
}

/// Shown on the dashboard when a backup is due.
class BackupReminder extends ConsumerWidget {
  const BackupReminder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) return const SizedBox.shrink();
    final last = settings.lastBackupAt;
    final now = ref.read(clockProvider).nowUtc();
    if (last != null && now.difference(last) < backupReminderAfter) {
      return const SizedBox.shrink();
    }
    final locale = Localizations.localeOf(context).languageCode;
    return Card(
      key: const Key('backupReminder'),
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: ListTile(
        leading: const Icon(Icons.backup_outlined, size: 32),
        title: Text(l.backupReminderTitle),
        subtitle: Text(
          last == null
              ? l.backupNever
              : l.backupLast(formatDateTime(last, locale)),
        ),
        trailing: FilledButton(
          onPressed: () => makeBackup(context, ref),
          child: Text(l.backupMake),
        ),
      ),
    );
  }
}
