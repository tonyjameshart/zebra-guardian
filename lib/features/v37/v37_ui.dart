import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../companion/companion_page.dart';

bool v37Es(BuildContext c) => c.strings.isSpanish;
String v37T(BuildContext c, String en, String es) => v37Es(c) ? es : en;

/// Big pill button (Tony UI picks: large pill actions).
Widget v37Pill(
  BuildContext context,
  String label, {
  VoidCallback? onPressed,
  IconData? icon,
  bool filled = true,
}) {
  final style = FilledButton.styleFrom(
    minimumSize: const Size(0, 56),
    shape: const StadiumBorder(),
  );
  final child = icon == null
      ? Text(label)
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(width: 8),
            Flexible(child: Text(label)),
          ],
        );
  return filled
      ? FilledButton(onPressed: onPressed, style: style, child: child)
      : FilledButton.tonal(onPressed: onPressed, style: style, child: child);
}

/// Bottom "Log with Zara" pill.
Widget logWithZaraPill(BuildContext context, LogRepository repo) {
  return SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: v37Pill(
        context,
        v37T(context, 'Log with Zara', 'Registra con Zara'),
        icon: Icons.chat_bubble_outline,
        filled: false,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CompanionPage(repository: repo),
          ),
        ),
      ),
    ),
  );
}

Widget v37Card(BuildContext context, Widget child) => Card(
  margin: const EdgeInsets.only(bottom: AppSpacing.md),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
);

void v37Snack(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
