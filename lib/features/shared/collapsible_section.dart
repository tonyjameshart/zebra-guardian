/// Long-list section, collapsed by default (Tony, 2026-12-17):
/// every long list/section in the app starts collapsed so pages
/// stay scannable; one accessible tap expands it. Expansion is
/// remembered for the session via PageStorage (same storageKey),
/// but a fresh app start returns to collapsed. Same widget,
/// order and behaviour on Android and iOS.
library;

import 'package:flutter/material.dart';

class CollapsibleSection extends StatelessWidget {
  const CollapsibleSection({
    super.key,
    required this.title,
    required this.storageKey,
    required this.children,
    this.subtitle,
    this.icon,
    this.count,
    this.initiallyExpanded = false,
  });

  final String title;
  final String storageKey;
  final List<Widget> children;
  final String? subtitle;
  final IconData? icon;
  final int? count;

  /// True only where the user already asked to see the list
  /// (search results, a deep-linked section).
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        key: PageStorageKey<String>('collapsible-$storageKey'),
        initiallyExpanded: initiallyExpanded,
        maintainState: true,
        minTileHeight: 56,
        leading: icon == null ? null : Icon(icon),
        title: Text(count == null ? title : '$title ($count)'),
        subtitle: subtitle == null ? null : Text(subtitle!),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
