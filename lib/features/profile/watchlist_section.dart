import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../packs/condition_pack.dart';

/// The histamine trigger watchlist UI: the active pack's trigger
/// categories with a switch per trigger. Watched triggers are stored in
/// the encrypted local store and surface as one-tap factor chips in the
/// Log tab. Informational only; watching a trigger is a note to keep an
/// eye on it, not a finding about the user.
class WatchlistSection extends StatefulWidget {
  const WatchlistSection({
    super.key,
    required this.repository,
    required this.pack,
  });

  final LogRepository repository;
  final ConditionPack pack;

  @override
  State<WatchlistSection> createState() => _WatchlistSectionState();
}

class _WatchlistSectionState extends State<WatchlistSection> {
  Set<String> _watched = const {};
  StreamSubscription<List<WatchedTrigger>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.repository.watchWatchedTriggers().listen((watched) {
      if (mounted) {
        setState(() => _watched = {for (final w in watched) w.name});
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Display follows the app language (v16 pack-content pass); the
    // stored watched names and categories stay canonical English.
    final spanish = context.appLanguage == AppLanguage.spanish;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final category in widget.pack.triggerCategories) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Text(
                spanish ? category.nameLabelEs : category.name,
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (var i = 0; i < category.triggers.length; i++)
              SwitchListTile(
                title: Text(
                  spanish
                      ? category.triggerLabelEs(i)
                      : category.triggers[i],
                ),
                value: _watched.contains(category.triggers[i]),
                onChanged: (watched) => widget.repository.setTriggerWatched(
                  name: category.triggers[i],
                  category: category.name,
                  watched: watched,
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
