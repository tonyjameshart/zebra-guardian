import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/database/log_repository.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';

/// The privacy receipt (v17 change set 4): every network call the
/// app has made, listed from the local ledger. The app's only
/// network traffic is user-initiated barcode lookup, in two forms:
/// the Open Food Facts product call, and — only when that misses
/// and a build-time Brave key exists — the Brave web-search backup.
/// Both send the barcode digits and nothing else; this screen is
/// the standing proof of that claim, and it says plainly that the
/// ledger starts with v17 rather than pretending to cover earlier
/// versions.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key, required this.repository});

  final LogRepository repository;

  String _outcomeLabel(AppStrings s, String outcome) => switch (outcome) {
        'ok' => s.privacyOutcomeFound,
        'not_found' => s.privacyOutcomeNotFound,
        _ => s.privacyOutcomeFailed,
      };


  Future<void> _export(BuildContext context, List<NetworkCallRow> calls) async {
    final s = context.strings;
    final lines = <String>[
      s.privacyTitle,
      '',
      for (final call in calls)
        '${formatDateTimeYmdHm(call.at)}  ${call.detail}  '
            '${_outcomeLabel(s, call.outcome)}'
            '${call.responseBytes == null ? '' : '  ${s.privacyResponseBytes(call.responseBytes!)}'}',
    ];
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/zebra-guardian-network-activity.txt');
      await file.writeAsString(lines.join('\n'), flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: s.privacyTitle),
      );
    } catch (_) {
      // Sharing is best-effort; the list on screen is the receipt.
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.privacyTitle)),
      body: StreamBuilder<List<NetworkCallRow>>(
        stream: repository.watchNetworkCalls(),
        builder: (context, snapshot) {
          final calls = snapshot.data ?? const <NetworkCallRow>[];
          final now = DateTime.now();
          final thisMonth = calls
              .where((c) => c.at.year == now.year && c.at.month == now.month)
              .length;
          final allBarcode =
              calls.every((c) => c.endpointClass == 'barcode_lookup');
          return ListView(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, pageBottomInset(context, AppSpacing.lg)),
            children: [
              Text(s.privacyBody),
              const SizedBox(height: AppSpacing.sm),
              Text(
                s.privacyLedgerStarts,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                s.privacyCallsThisMonth(thisMonth),
                style: theme.textTheme.titleMedium,
              ),
              if (calls.isNotEmpty && allBarcode) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(s.privacyAllBarcode),
              ],
              const SizedBox(height: AppSpacing.md),
              if (calls.isEmpty)
                Text(s.privacyNoCalls)
              else
                for (final call in calls)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.barcode_reader),
                    title: Text(call.detail),
                    subtitle: Text(
                      '${formatDateTimeYmdHm(call.at)} · ${_outcomeLabel(s, call.outcome)}'
                      '${call.responseBytes == null ? '' : ' · ${s.privacyResponseBytes(call.responseBytes!)}'}',
                    ),
                  ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed:
                    calls.isEmpty ? null : () => _export(context, calls),
                icon: const Icon(Icons.ios_share),
                label: Text(s.privacyExportAction),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
