/// Searchable Help Center + topic detail (v41 onboarding/help).
///
/// Accessible by construction: one scrolling list, no fixed
/// heights, 48dp+ targets, headings announced as headings,
/// selected filter chips carry a check + words (never color
/// alone), and search works in English and Spanish whichever
/// language the app is showing. Safe at narrow widths, in dark
/// themes, and at 2x text scale (pinned by widget tests).
library;

import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../shared/collapsible_section.dart';
import 'help_entry.dart';
import 'help_registry.dart';

String _t(bool es, String en, String esText) => es ? esText : en;

/// Opens the Help Center, optionally pre-filtered to a Zara
/// context id (`ZaraContextId.name`) or a starting category.
/// This is the one call the shell, Profile, onboarding, and the
/// Zara sheet need; see help.dart for the integration patch.
Future<void> openHelpCenter(
  BuildContext context, {
  String? zaraContext,
  HelpCategory? category,
  String? entryId,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => HelpCenterPage(
        initialZaraContext: zaraContext,
        initialCategory: category,
        initialEntryId: entryId,
      ),
    ),
  );
}

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({
    super.key,
    this.initialZaraContext,
    this.initialCategory,
    this.initialEntryId,
  });

  /// Zara context id to pre-filter to, e.g. `pantryScan`.
  final String? initialZaraContext;
  final HelpCategory? initialCategory;

  /// Topic to open immediately (deep link from a card/button).
  final String? initialEntryId;

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final _search = TextEditingController();
  HelpCategory? _category;
  HelpPlatform _platform = HelpPlatform.all;
  bool _contextOnly = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _contextOnly = widget.initialZaraContext != null;
    final entryId = widget.initialEntryId;
    if (entryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final entry = HelpRegistry.byId(entryId);
        if (entry != null && mounted) _open(entry);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(HelpEntry entry) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => HelpEntryPage(entry: entry)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    final results = HelpRegistry.search(
      _search.text,
      category: _category,
      platform: _platform,
      zaraContext: _contextOnly ? widget.initialZaraContext : null,
    );
    return Scaffold(
      appBar: AppBar(title: Text(_t(es, 'Help', 'Ayuda'))),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        _t(
                          es,
                          'How Zebra Guardian works',
                          'Cómo funciona Zebra Guardian',
                        ),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: _t(es, 'Search help', 'Buscar en la ayuda'),
                        hintText: _t(
                          es,
                          'Try: barcode, voice, backup',
                          'Prueba: código, voz, copia',
                        ),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: _t(
                                  es,
                                  'Clear search',
                                  'Borrar búsqueda',
                                ),
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(_search.clear),
                              ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Platform filter: differences are labelled, not hidden.
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final platform in HelpPlatform.values)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.sm,
                              ),
                              child: FilterChip(
                                label: Text(
                                  platform == HelpPlatform.all
                                      ? _t(
                                          es,
                                          'All platforms',
                                          'Todas las plataformas',
                                        )
                                      : platform.title(es),
                                ),
                                selected: _platform == platform,
                                onSelected: (_) =>
                                    setState(() => _platform = platform),
                              ),
                            ),
                          if (widget.initialZaraContext != null)
                            FilterChip(
                              label: Text(
                                _t(es, 'This page first', 'Esta página'),
                              ),
                              selected: _contextOnly,
                              onSelected: (value) =>
                                  setState(() => _contextOnly = value),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.sm,
                            ),
                            child: FilterChip(
                              label: Text(_t(es, 'Everything', 'Todo')),
                              selected: _category == null,
                              onSelected: (_) =>
                                  setState(() => _category = null),
                            ),
                          ),
                          for (final category in HelpCategory.values)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.sm,
                              ),
                              child: FilterChip(
                                label: Text(category.title(es)),
                                selected: _category == category,
                                onSelected: (selected) => setState(
                                  () => _category = selected ? category : null,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _t(
                          es,
                          '${results.length} help topics',
                          '${results.length} temas de ayuda',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (results.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        _t(
                          es,
                          'No help topic matches that yet. Try a shorter '
                              'word, clear the filters, or ask Zara with '
                              'the bubble on the main pages.',
                          'Ningún tema coincide todavía. Prueba una palabra '
                              'más corta, borra los filtros o pregunta a '
                              'Zara con la burbuja en las páginas principales.',
                        ),
                      ),
                    ),
                  ),
                // Browsing: categories collapsed by default (long
                // list). Searching/filtering: flat results.
                if (_search.text.trim().isNotEmpty || _category != null) ...[
                  for (final entry in results)
                    Card(
                      child: ListTile(
                        minTileHeight: 56,
                        leading: const Icon(Icons.help_outline),
                        title: Text(entry.title(es)),
                        subtitle: Text(
                          '${entry.category.title(es)} · '
                          '${entry.platform.title(es)}\n${entry.body(es)}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(entry),
                      ),
                    ),
                ] else ...[
                  for (final category in HelpCategory.values)
                    if (results.any((e) => e.category == category))
                      CollapsibleSection(
                        title: category.title(es),
                        storageKey: 'help-${category.name}',
                        icon: Icons.help_outline,
                        count: results
                            .where((e) => e.category == category)
                            .length,
                        children: [
                          for (final entry in results.where(
                            (e) => e.category == category,
                          ))
                            Card(
                              child: ListTile(
                                minTileHeight: 56,
                                leading: const Icon(Icons.help_outline),
                                title: Text(entry.title(es)),
                                subtitle: Text(
                                  '${entry.category.title(es)} · '
                                  '${entry.platform.title(es)}\n${entry.body(es)}',
                                ),
                                isThreeLine: true,
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _open(entry),
                              ),
                            ),
                        ],
                      ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One help topic: what it is, numbered steps, tips, labelled
/// Android/iOS notes, and related topics.
class HelpEntryPage extends StatelessWidget {
  const HelpEntryPage({super.key, required this.entry});

  final HelpEntry entry;

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    final related = [
      for (final id in entry.relatedIds)
        if (HelpRegistry.byId(id) != null) HelpRegistry.byId(id)!,
    ];
    Widget heading(String text) => Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.lg,
          bottom: AppSpacing.sm,
        ),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(_t(es, 'Help', 'Ayuda'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Semantics(
            header: true,
            child: Text(
              entry.title(es),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Chip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(entry.category.title(es)),
              ),
              Chip(
                avatar: const Icon(Icons.phone_android_outlined, size: 18),
                label: Text(entry.platform.title(es)),
              ),
              Chip(
                avatar: const Icon(Icons.devices_outlined, size: 18),
                label: Text(entry.parity.title(es)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SelectableText(entry.body(es)),
          heading(_t(es, 'Steps', 'Pasos')),
          for (var i = 0; i < entry.steps(es).length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 14, child: Text('${i + 1}')),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: SelectableText(entry.steps(es)[i])),
                ],
              ),
            ),
          heading(_t(es, 'Tips', 'Consejos')),
          for (final tip in entry.tips(es))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: SelectableText(tip)),
                ],
              ),
            ),
          heading(_t(es, 'Android & iOS', 'Android e iOS')),
          for (final note in entry.platformNotes(es))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.devices_outlined, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: SelectableText(note)),
                ],
              ),
            ),
          if (related.isNotEmpty) ...[
            heading(_t(es, 'Related help', 'Ayuda relacionada')),
            for (final topic in related)
              Card(
                child: ListTile(
                  minTileHeight: 56,
                  title: Text(topic.title(es)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => HelpEntryPage(entry: topic),
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            _t(
              es,
              'Zebra Guardian records what you enter. It does not '
                  'diagnose, and it does not tell you what to take. '
                  'Bring questions about your care to your clinician.',
              'Zebra Guardian registra lo que introduces. No '
                  'diagnostica ni te dice qué tomar. Lleva las '
                  'preguntas sobre tu cuidado a tu médico.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
