import 'package:flutter/material.dart';

import '../../core/database/episode_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'med_responses_section.dart';

/// Standalone medication trials (Q12.4, Tony, 2026-11-23): trials do
/// not have to belong to an episode. This page is their home; the
/// episode detail page shows the same section scoped to one episode.
class MedTrialPage extends StatelessWidget {
  const MedTrialPage({super.key, required this.episodeRepository});

  final EpisodeRepository episodeRepository;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.medTrialTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, pageBottomInset(context, 24)),
        children: [
          MedResponsesSection(
            episodeRepository: episodeRepository,
            episodeId: null,
          ),
        ],
      ),
    );
  }
}
