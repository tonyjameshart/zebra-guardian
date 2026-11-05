import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/backup/backup_service.dart';
import '../../core/database/log_repository.dart';
import '../../core/photos/photo_store.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';

/// The quiet backup-age line (v17 change set 3): when the last
/// backup was made, or that none has been. It appears under the
/// backup buttons here and on the Profile backup card. It is a
/// line of text, never a popup, never a badge, and it never appears
/// on Today: a backup reminder should be findable, not nagging.
class LastBackupLine extends StatelessWidget {
  const LastBackupLine({super.key, required this.repository});

  final LogRepository repository;

  /// The setting key the export flow writes after a backup succeeds.
  static const String settingKey = 'last_backup_at';

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return StreamBuilder<String?>(
      stream: repository.watchSetting(settingKey),
      builder: (context, snapshot) {
        final raw = snapshot.data;
        final at = raw == null ? null : DateTime.tryParse(raw);
        if (at == null) {
          return Text(s.noBackupYet, style: theme.textTheme.bodySmall);
        }
        final now = DateTime.now();
        final days = DateTime(now.year, now.month, now.day)
            .difference(DateTime(at.year, at.month, at.day))
            .inDays;
        final line = days <= 0
            ? s.lastBackupToday
            : days == 1
                ? s.lastBackupOneDay
                : s.lastBackupDays(days);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(line, style: theme.textTheme.bodySmall),
            if (days > 30)
              Text(
                s.backupOldWarning,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.tokens.caution,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Backup and restore for moving to a new device. The backup file is
/// encrypted with a password the user chooses (PBKDF2 + AES-GCM); the
/// password is never stored. Import replaces everything currently in
/// the app, and says so plainly before it happens.
class BackupSection extends StatefulWidget {
  const BackupSection({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  static const BackupService _service = BackupService();
  bool _busy = false;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<String?> _askPassword({required bool confirmField}) async {
    final s = context.strings;
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          confirmField ? s.setBackupPasswordTitle : s.backupPasswordTitle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(labelText: s.passwordLabel),
            ),
            if (confirmField) ...[
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: s.typeAgainLabel,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(s.passwordNoRecovery),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () {
              final password = passwordController.text;
              if (password.isEmpty) return;
              if (confirmField && password != confirmController.text) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text(s.passwordsDontMatch)),
                );
                return;
              }
              Navigator.of(dialogContext).pop(password);
            },
            child: Text(s.continueAction),
          ),
        ],
      ),
    );
    passwordController.dispose();
    confirmController.dispose();
    return result;
  }

  Future<void> _export() async {
    final password = await _askPassword(confirmField: true);
    if (password == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final bytes = await _service.exportBackup(
        widget.repository,
        password,
        photoStore: PhotoStore(widget.repository),
      );
      // The backup exists now; record when, for the quiet age line.
      await widget.repository.setSetting(
        LastBackupLine.settingKey,
        DateTime.now().toIso8601String(),
      );
      final folder = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final file = File(
        '${folder.path}/zebra-guardian-backup-$stamp.zgbak',
      );
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      setState(() => _busy = false);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: context.strings.backupShareSubject,
          text: context.strings.backupShareText,
        ),
      );
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(context.strings.backupFailed('$e'));
    }
  }

  Future<void> _import() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;
    final bytes = picked.files.single.bytes;
    if (bytes == null) {
      _snack(context.strings.couldNotReadFile);
      return;
    }
    final password = await _askPassword(confirmField: false);
    if (password == null || !mounted) return;

    // Inspect before confirming (v17): the backup is decrypted and
    // validated first, so a backup carrying a large photo library
    // says so BEFORE anything is replaced, not after.
    setState(() => _busy = true);
    final BackupInspection inspection;
    try {
      inspection = await _service.inspectBackup(bytes, password);
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(e.message);
      return;
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(context.strings.backupImportFailed('$e'));
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);

    final photoMb =
        (inspection.photoTotalBytes / (1024 * 1024)).ceil();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.strings.replaceEverythingTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.strings.replaceEverythingBody),
            if (inspection.photoTotalBytes > 10 * 1024 * 1024) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(context.strings.backupPhotosWarning(photoMb)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.strings.replaceEverythingAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _service.restoreInspected(
        widget.repository,
        inspection,
        photoStore: PhotoStore(widget.repository),
      );
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(context.strings.backupRestored);
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(context.strings.backupImportFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.strings.backupTitle,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(context.strings.backupBody),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : _export,
                icon: const Icon(Icons.upload_file_outlined),
                label: Text(context.strings.exportBackupAction),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _import,
                icon: const Icon(Icons.download_outlined),
                label: Text(context.strings.importBackupAction),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LastBackupLine(repository: widget.repository),
        if (_busy) ...[
          const SizedBox(height: AppSpacing.md),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
