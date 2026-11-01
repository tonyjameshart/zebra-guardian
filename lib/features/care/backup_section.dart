import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/backup/backup_service.dart';
import '../../core/database/log_repository.dart';
import '../../theme.dart';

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
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(confirmField ? 'Set a backup password' : 'Backup password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            if (confirmField) ...[
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Type it again',
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'There is no recovery if you forget it. The password is '
              'never stored by the app.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final password = passwordController.text;
              if (password.isEmpty) return;
              if (confirmField && password != confirmController.text) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('The two passwords do not match.'),
                  ),
                );
                return;
              }
              Navigator.of(dialogContext).pop(password);
            },
            child: const Text('Continue'),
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
      final bytes = await _service.exportBackup(widget.repository, password);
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
          subject: 'Zebra Guardian backup',
          text: 'Encrypted Zebra Guardian backup. Keep the password safe; '
              'there is no recovery without it.',
        ),
      );
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack('Backup failed: $e');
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
      _snack('Could not read that file.');
      return;
    }
    final password = await _askPassword(confirmField: false);
    if (password == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Replace everything?'),
        content: const Text(
          'Importing a backup replaces ALL data currently in the app: '
          'logs, vitals, favorites, pantry, profile, everything. There '
          'is no undo. Export a backup of the current data first if '
          'you might want it back.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Replace everything'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _service.importBackup(widget.repository, bytes, password);
      if (!mounted) return;
      setState(() => _busy = false);
      _snack('Backup restored. Your data is now from the backup file.');
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack('Import failed, nothing was changed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Backup and restore', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Move your data to a new device with one encrypted backup '
          'file. The file is protected by a password you choose. '
          'Nothing is uploaded anywhere by the app; you send the file '
          'yourself.',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : _export,
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('Export backup'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _import,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Import backup'),
              ),
            ),
          ],
        ),
        if (_busy) ...[
          const SizedBox(height: AppSpacing.md),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
