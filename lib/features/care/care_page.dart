import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/episode.dart';
import '../../core/models/log_entries.dart';
import '../../core/patterns/digest.dart';
import '../../core/patterns/episode_summary.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../billing/entitlement.dart';
import '../billing/plus_page.dart';
import '../demo/celiac_resources.dart';
import '../demo/demo_config.dart';
import '../evidence/doctor_report.dart';
import '../evidence/doctor_report_pdf.dart';
import '../evidence/fhir_export_service.dart';
import '../evidence/report_language.dart';
import '../evidence/research_export_service.dart';
import '../evidence/visit_summary.dart';
import '../import/mychart_care_team.dart';
import '../packs/condition_pack.dart';
import 'backup_section.dart';
import 'care_sections.dart';
import 'care_team.dart';
import 'doctor_report_pdf_page.dart';
import 'visit_prep_page.dart';

enum _ExportFormat { doctorReport, fhirJson, researchCsv, dataQuality }

/// Report scope (2026-12-07, Flair borrow): the Doctor Report can
/// cover all time or just the last 30 / 14 days. The other export
/// formats are full-history by design and ignore it.
enum _ReportWindow {
  all,
  days30,
  days14;

  int? get days => switch (this) {
    _ReportWindow.all => null,
    _ReportWindow.days30 => 30,
    _ReportWindow.days14 => 14,
  };
}

EvidenceExportKind _kindFor(_ExportFormat format) => switch (format) {
  _ExportFormat.doctorReport => EvidenceExportKind.doctorReport,
  _ExportFormat.fhirJson => EvidenceExportKind.fhir,
  _ExportFormat.researchCsv => EvidenceExportKind.researchCsv,
  _ExportFormat.dataQuality => EvidenceExportKind.dataQuality,
};

/// Care: the care team evidence layer. Generates the Doctor Report or
/// FHIR R4 JSON export from the local store completely on-device.
///
/// v16: the page is localized like the rest of the app; the Doctor
/// Report carries a per-report language choice (English / Spanish /
/// both, defaulting to the app language); the MyChart import entry
/// point lives here next to the saved care team list.
class CarePage extends StatefulWidget {
  const CarePage({
    super.key,
    required this.repository,
    this.settingsRepository,
    this.demoDataActive = false,
  });

  final LogRepository repository;

  /// The real store's repository, passed when [repository] is
  /// the sandboxed demo-data store: entitlement and billing
  /// always live in the real store, even while demo data is on
  /// screen (2026-11-10). Before this, the Care tab read its
  /// entitlement from the data store, so in demo mode a real
  /// Plus user read as Free here, and the Plus page opened from
  /// this tab would have recorded a real purchase's entitlement
  /// into the demo store instead of the real one.
  final LogRepository? settingsRepository;

  /// True while the shell is showing the sandboxed demo
  /// dataset; exports built here are stamped as demo data.
  final bool demoDataActive;

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  _ExportFormat _format = _ExportFormat.doctorReport;
  String? _output;
  bool _busy = false;
  Entitlement _entitlement = const Entitlement();

  /// The per-report language choice; null means "follow the app
  /// language", resolved at build time.
  ReportLanguage? _reportLanguage;

  /// The language the current output was built in, so the PDF
  /// preview matches the text export it came from.
  ReportLanguage _builtReportLanguage = ReportLanguage.english;

  /// Report scope (2026-12-07, Flair borrow): the window and the
  /// picked packs for the Doctor Report. Empty picked set means
  /// all packs.
  _ReportWindow _window = _ReportWindow.all;
  Set<String> _selectedPackIds = {};

  /// Settings, entitlement, and billing read and write the
  /// real store even when this page is showing demo data.
  LogRepository get _settings => widget.settingsRepository ?? widget.repository;

  StreamSubscription<String?>? _tierSub;
  StreamSubscription<String?>? _demoEnabledSub;
  StreamSubscription<String?>? _demoTierSub;
  PackDemoState _demoState = const PackDemoState();

  AllergyProfile _profile = AllergyProfile.defaults();
  StreamSubscription<AllergyProfile>? _profileSub;

  /// The packs toggled on in the real app (T1 active set), for the
  /// scope picker chips. Defaults to the profile's primary pack
  /// until the load lands, so the page never shows an empty chip
  /// row while waiting.
  Set<String> _activePackIds = {'celiac'};

  /// The active set, falling back to the primary pack if it is
  /// ever empty (it never should be — the last-pack guard in T3
  /// never stores an empty set).
  Set<String> get _activeIds =>
      _activePackIds.isEmpty ? {_profile.packId} : _activePackIds;

  @override
  void initState() {
    super.initState();
    _profileSub = widget.repository.watchProfile().listen((p) {
      if (!mounted) return;
      setState(() => _profile = p);
      widget.repository.getActivePackSet(p.packId).then((set) {
        if (!mounted) return;
        if (_profile.packId != p.packId) return;
        setState(() => _activePackIds = set.packIds);
      });
    });
    _tierSub = _settings.watchSetting(kEntitlementTierKey).listen((tier) {
      if (!mounted) return;
      setState(() {
        _entitlement = Entitlement(tier: EntitlementTier.fromStorage(tier));
      });
    });
    _demoEnabledSub = _settings.watchSetting(kDemoModeEnabledKey).listen((v) {
      if (!mounted) return;
      setState(() {
        _demoState = _demoState.copyWith(enabled: v == 'true');
      });
    });
    _demoTierSub = _settings.watchSetting(kDemoTierKey).listen((v) {
      if (!mounted) return;
      setState(() {
        _demoState = _demoState.copyWith(tier: DemoTier.fromStorage(v));
      });
    });
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _tierSub?.cancel();
    _demoEnabledSub?.cancel();
    _demoTierSub?.cancel();
    super.dispose();
  }

  bool get _formatLocked =>
      !canUseExportWithDemo(_entitlement, _kindFor(_format), demo: _demoState);

  ReportLanguage get _effectiveReportLanguage =>
      _reportLanguage ??
      (context.appLanguage == AppLanguage.spanish
          ? ReportLanguage.spanish
          : ReportLanguage.english);

  // The entitlement watcher in initState picks up any purchase made on
  // the Plus page; nothing to re-read here.
  Future<void> _openPlus() =>
      PlusPage.open(context, settings: _settings, demoState: _demoState);

  List<SymptomEntry> _lastSymptoms = const [];
  List<MealEntry> _lastMeals = const [];
  List<PatternFinding> _lastFindings = const [];
  List<FlareEpisode> _lastEpisodes = const [];
  List<EpisodeMedResponse> _lastResponses = const [];
  List<PainEntry> _lastPains = const [];
  List<BristolEntry> _lastBristols = const [];
  String _displayName = '';
  EpisodeSummary? _lastEpisodeSummary;

  String _formatLabel(AppStrings s) => switch (_format) {
    _ExportFormat.doctorReport => s.formatDoctorReport,
    _ExportFormat.fhirJson => s.formatFhir,
    _ExportFormat.researchCsv => s.formatResearchCsv,
    _ExportFormat.dataQuality => s.formatDataQuality,
  };

  /// Symptoms inside the chosen window and (when packs are picked)
  /// inside one of the picked packs' vocabularies. A custom symptom
  /// in no pack's vocabulary belongs to no pack, so picking a pack
  /// leaves it out — that is the picker's job.
  List<SymptomEntry> _scopeSymptoms(List<SymptomEntry> symptoms) {
    final days = _window.days;
    final now = DateTime.now();
    final cutoff = days == null
        ? null
        : DateTime(
            now.year,
            now.month,
            now.day,
          ).subtract(Duration(days: days - 1));
    return [
      for (final e in symptoms)
        if ((cutoff == null || !e.timestamp.isBefore(cutoff)) &&
            (_selectedPackIds.isEmpty ||
                packsForSymptom(
                  e.symptom,
                ).any((p) => _selectedPackIds.contains(p.id))))
          e,
    ];
  }

  /// Meals inside the chosen window. Meals carry no pack, so the
  /// pack picker does not filter them.
  List<MealEntry> _scopeMeals(List<MealEntry> meals) {
    final days = _window.days;
    if (days == null) return meals;
    final now = DateTime.now();
    final cutoff = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));
    return [
      for (final m in meals)
        if (!m.timestamp.isBefore(cutoff)) m,
    ];
  }

  /// Window-only scope for entry types that carry no pack
  /// (pain, Bristol), mirroring [_scopeMeals].
  List<T> _scopeByWindow<T>(List<T> entries, DateTime Function(T) at) {
    final days = _window.days;
    if (days == null) return entries;
    final now = DateTime.now();
    final cutoff = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));
    return [
      for (final e in entries)
        if (!at(e).isBefore(cutoff)) e,
    ];
  }

  Future<void> _buildExport() async {
    if (_formatLocked) {
      await _openPlus();
      return;
    }
    setState(() => _busy = true);
    final symptoms = await widget.repository.symptoms();
    final meals = await widget.repository.meals();
    final medications = await widget.repository.medications();
    final vitals = await widget.repository.vitals();
    final pains = await widget.repository.pains();
    final bristols = await widget.repository.bristols();
    _displayName =
        (await widget.repository.getSetting('patient_display_name') ?? '')
            .trim();
    final findings = PatternDetector().detect(symptoms: symptoms, meals: meals);
    final episodeRepo = widget.repository.episodeRepository;
    final flareEpisodes = await episodeRepo.episodes();
    final medResponses = await episodeRepo.medResponses();
    final now = DateTime.now();
    // Report scope (2026-12-07, Flair borrow): the Doctor Report
    // can be narrowed to a window and to picked packs. The other
    // formats stay full-history. Findings are recomputed from the
    // scoped lists so the patterns match the report's scope; the
    // Yao episode layer keeps the full history (it is a separate
    // layer, Q12.6). The PDF preview reads the _last* lists, so
    // they carry the scoped lists for the Doctor Report.
    var reportSymptoms = symptoms;
    var reportMeals = meals;
    var reportFindings = findings;
    if (_format == _ExportFormat.doctorReport) {
      reportSymptoms = _scopeSymptoms(symptoms);
      reportMeals = _scopeMeals(meals);
      reportFindings = PatternDetector().detect(
        symptoms: reportSymptoms,
        meals: reportMeals,
      );
    }
    _lastSymptoms = _format == _ExportFormat.doctorReport
        ? reportSymptoms
        : symptoms;
    _lastMeals = _format == _ExportFormat.doctorReport ? reportMeals : meals;
    _lastFindings = _format == _ExportFormat.doctorReport
        ? reportFindings
        : findings;
    _lastPains = _format == _ExportFormat.doctorReport
        ? _scopeByWindow(pains, (e) => e.timestamp)
        : pains;
    _lastBristols = _format == _ExportFormat.doctorReport
        ? _scopeByWindow(bristols, (e) => e.timestamp)
        : bristols;
    _lastEpisodes = flareEpisodes;
    _lastResponses = medResponses;
    _lastEpisodeSummary = summarizeEpisodes(
      episodes: flareEpisodes,
      meals: meals,
      responses: medResponses,
    );
    _builtReportLanguage = _effectiveReportLanguage;

    String result;
    switch (_format) {
      case _ExportFormat.doctorReport:
        result = buildDoctorReport(
          displayName: _displayName,
          symptoms: reportSymptoms,
          meals: reportMeals,
          findings: reportFindings,
          generatedAt: now,
          language: _builtReportLanguage,
          digest: buildWeeklyDigest(
            symptoms: reportSymptoms,
            meals: reportMeals,
            findings: reportFindings,
            now: now,
          ),
          demoData: widget.demoDataActive,
          pains: _lastPains,
          bristols: _lastBristols,
          flareEpisodes: flareEpisodes,
          medResponses: medResponses,
          episodeSummary: _lastEpisodeSummary,
        );
      case _ExportFormat.fhirJson:
        result = const FhirExportService().buildBundleJson(
          symptoms: symptoms,
          meals: meals,
          medications: medications,
          vitals: vitals,
          findings: findings,
          generatedAt: now,
          demoData: widget.demoDataActive,
        );
      case _ExportFormat.researchCsv:
        result = const ResearchExportService().buildResearchCsv(
          symptoms: symptoms,
          meals: meals,
          medications: medications,
          vitals: vitals,
        );
      case _ExportFormat.dataQuality:
        final bundle = const FhirExportService().buildBundle(
          symptoms: symptoms,
          meals: meals,
          medications: medications,
          vitals: vitals,
          findings: findings,
          generatedAt: now,
        );
        final counts = <String, int>{};
        for (final entry in bundle['entry'] as List<dynamic>) {
          final resource =
              (entry as Map<String, dynamic>)['resource']
                  as Map<String, dynamic>;
          final type = resource['resourceType'] as String;
          counts[type] = (counts[type] ?? 0) + 1;
        }
        result = const ResearchExportService().buildDataQualityReport(
          symptoms: symptoms,
          meals: meals,
          medications: medications,
          vitals: vitals,
          findingsCount: findings.length,
          fhirResourceCounts: counts,
          generatedAt: now,
          demoData: widget.demoDataActive,
        );
    }

    if (!mounted) return;
    setState(() {
      _output = result;
      _busy = false;
    });
  }

  /// Generates the printable PDF on-device (no network) and opens a
  /// preview with print and share actions.
  Future<void> _openPdf() async {
    final model = buildDoctorReportModel(
      displayName: _displayName,
      symptoms: _lastSymptoms,
      meals: _lastMeals,
      findings: _lastFindings,
      generatedAt: DateTime.now(),
      language: _builtReportLanguage,
      digest: buildWeeklyDigest(
        symptoms: _lastSymptoms,
        meals: _lastMeals,
        findings: _lastFindings,
      ),
      demoData: widget.demoDataActive,
      pains: _lastPains,
      bristols: _lastBristols,
      flareEpisodes: _lastEpisodes,
      medResponses: _lastResponses,
      episodeSummary: _lastEpisodeSummary,
    );
    final bytes = await buildDoctorReportPdf(model);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DoctorReportPdfPage(bytes: bytes),
      ),
    );
  }

  void _copyToClipboard() {
    final output = _output;
    if (output == null) return;
    Clipboard.setData(ClipboardData(text: output));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.strings.copiedSnack(_formatLabel(context.strings)),
        ),
      ),
    );
  }

  /// Display label for a stored care-team role: the roles the
  /// parsers assign get string-table labels; a specialty from the
  /// export displays as stored.
  String _roleDisplay(AppStrings s, String role) {
    if (role == pcpRole) return s.primaryCareRole;
    if (role == prescriberRole) return s.prescriberRole;
    if (role == pharmacyRole) return s.pharmacyRole;
    return role;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        pageBottomInset(context, AppSpacing.lg),
      ),
      children: [
        Text(s.careTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(s.careBody),
        // Visit prep (2026-12-07, borrowed from Novellia's
        // appointment-prep flow): what changed in the last 14
        // days plus the patient's own questions, as a one-page
        // summary to share. It sits above the export formats
        // because it is the visit-facing half of the same job.
        const SizedBox(height: AppSpacing.md),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: Text(s.visitPrepTitle),
            subtitle: Text(s.visitPrepIntro(visitSummaryWindowDays)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => VisitPrepPage(repository: widget.repository),
              ),
            ),
          ),
        ),
        // Demo builds only: the seeded celiac resources directory
        // (Book 1, Appendix B), bundled with the demo flavors and
        // readable fully offline (demo-build-spec.md section 7).
        if (DemoConfig.isDemo) ...[
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Celiac resources'),
              subtitle: const Text(
                'Organizations, apps, pantry staples, and kitchen tools '
                'from Gluten-Free From Day One, Appendix B.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CeliacResourcesPage(),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<_ExportFormat>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: _ExportFormat.doctorReport,
              label: Text(s.segmentReport),
              icon: const Icon(Icons.description_outlined),
            ),
            const ButtonSegment(
              value: _ExportFormat.fhirJson,
              label: Text('FHIR R4'),
              icon: Icon(Icons.code),
            ),
            const ButtonSegment(
              value: _ExportFormat.researchCsv,
              label: Text('CSV'),
              icon: Icon(Icons.table_chart_outlined),
            ),
            ButtonSegment(
              value: _ExportFormat.dataQuality,
              label: Text(s.segmentQuality),
              icon: const Icon(Icons.fact_check_outlined),
            ),
          ],
          selected: {_format},
          onSelectionChanged: (selected) {
            setState(() {
              _format = selected.first;
              _output = null;
            });
          },
        ),
        if (_format == _ExportFormat.doctorReport) ...[
          const SizedBox(height: AppSpacing.md),
          Text(s.reportLanguageLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ReportLanguage>(
            showSelectedIcon: false,
            segments: [
              const ButtonSegment(
                value: ReportLanguage.english,
                label: Text('English'),
              ),
              const ButtonSegment(
                value: ReportLanguage.spanish,
                label: Text('Español'),
              ),
              ButtonSegment(
                value: ReportLanguage.both,
                label: Text(s.reportLanguageBoth),
              ),
            ],
            selected: {_effectiveReportLanguage},
            onSelectionChanged: (selected) {
              setState(() => _reportLanguage = selected.first);
            },
            style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(s.reportWindowLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<_ReportWindow>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: _ReportWindow.all,
                label: Text(s.reportWindowAll),
              ),
              ButtonSegment(
                value: _ReportWindow.days30,
                label: Text(s.reportWindow30),
              ),
              ButtonSegment(
                value: _ReportWindow.days14,
                label: Text(s.reportWindow14),
              ),
            ],
            selected: {_window},
            onSelectionChanged: (selected) {
              setState(() {
                _window = selected.first;
                _output = null;
              });
            },
            style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(s.reportPacksLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          // FilterChip needs a Material ancestor; the page is a
          // bare list in the shell, so a transparent Material here
          // keeps the chips working wherever the page is hosted
          // (the import-entry test pumps it without a Scaffold).
          Material(
            type: MaterialType.transparency,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final pack in packsForIds(_activeIds))
                  FilterChip(
                    label: Text(pack.name),
                    selected: _selectedPackIds.contains(pack.id),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedPackIds = {..._selectedPackIds, pack.id};
                        } else {
                          _selectedPackIds = {..._selectedPackIds}
                            ..remove(pack.id);
                        }
                        _output = null;
                      });
                    },
                  ),
              ],
            ),
          ),
          if (_selectedPackIds.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(s.reportPacksNoneHint),
            ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (_formatLocked)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.plusLockedBody),
                  if (_demoState.enabled) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(s.careDemoTierHint),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: _openPlus,
                    icon: const Icon(Icons.lock_open_outlined),
                    label: Text(s.seePlusAction),
                  ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : _buildExport,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  _formatLocked
                      ? s.unlockExportAction(_formatLabel(s))
                      : s.buildExportAction(_formatLabel(s)),
                ),
              ),
            ),
            if (_output != null) ...[
              const SizedBox(width: AppSpacing.sm),
              IconButton.filledTonal(
                icon: const Icon(Icons.copy),
                tooltip: s.copyTooltip,
                onPressed: _copyToClipboard,
              ),
              if (_format == _ExportFormat.doctorReport) ...[
                const SizedBox(width: AppSpacing.sm),
                IconButton.filledTonal(
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  tooltip: s.printablePdfTooltip,
                  onPressed: _openPdf,
                ),
              ],
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (_output != null)
          Card(
            color: theme.colorScheme.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SelectableText(
                _output!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ),
          ),
        const Divider(height: 48),
        AppointmentsSection(repository: widget.repository),
        const Divider(height: 48),
        _careTeamSection(context),
        const Divider(height: 48),
        BackupSection(
          repository: widget.repository,
          demoDataActive: widget.demoDataActive,
        ),
      ],
    );
  }

  /// The saved care team (change set 3): everyone the imports have
  /// brought in, each removable. The list is the record the Doctor
  /// Report conversations start from; it never leaves the device.
  Widget _careTeamSection(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.careTeamTitle,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => showProviderDialog(context, widget.repository),
              icon: const Icon(Icons.add),
              label: Text(s.addProviderAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(s.careTeamBody),
        const SizedBox(height: AppSpacing.sm),
        StreamBuilder<List<CareTeamMember>>(
          stream: widget.repository.watchCareTeamMembers(),
          builder: (context, snapshot) {
            final members = snapshot.data ?? const <CareTeamMember>[];
            if (members.isEmpty) return Text(s.careTeamEmpty);
            return Column(
              children: [
                for (final member in members)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.medical_services_outlined),
                    title: Text(member.name),
                    subtitle: Text(
                      [
                        if (member.role.isNotEmpty)
                          _roleDisplay(s, member.role),
                        if (member.contact.isNotEmpty) member.contact,
                      ].join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: s.editTooltip,
                          onPressed: () => showProviderDialog(
                            context,
                            widget.repository,
                            existing: member,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: s.deleteTooltip,
                          onPressed: () =>
                              widget.repository.deleteCareTeamMember(member.id),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
