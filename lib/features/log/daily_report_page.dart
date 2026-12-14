import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../care/doctor_report_pdf_page.dart';
import '../evidence/daily_report.dart';
import '../evidence/doctor_report_pdf.dart';
import '../evidence/report_language.dart';
import 'log_entry_editor.dart';
import 'log_hub_page.dart';
import 'log_shared.dart';

/// The daily report (owner request, 2026-12-04): everything
/// logged on one day, pulled on demand — symptoms with
/// severities and sources (symptom log / check-in / feeling-well),
/// medications taken and skipped, meals, and vitals — under a
/// simple day summary. The share action renders the same day
/// through the Doctor Report's PDF machinery (one report format
/// in the app), ready to print or hand to a clinician. This page
/// supersedes the symptoms-only log report as the history view;
/// that page's per-entry source derivation is reused here.
/// Every row carries edit and remove actions (owner request,
/// 2026-12-07: "need to be able to edit logs if mistake is
/// made") using the same dialogs as the post-save result card;
/// the page watches the repository, so a fix shows at once.
class DailyReportPage extends StatefulWidget {
  const DailyReportPage({
    super.key,
    required this.repository,
    required this.day,
  });

  final LogRepository repository;

  /// The day to show first (any moment within it).
  final DateTime day;

  @override
  State<DailyReportPage> createState() => _DailyReportPageState();
}

class _DailyReportPageState extends State<DailyReportPage> {
  late DateTime _day;
  List<SymptomEntry> _symptoms = const [];
  List<MedicationEntry> _medications = const [];
  List<MealEntry> _meals = const [];
  List<VitalsEntry> _vitals = const [];
  List<PainEntry> _pains = const [];
  List<BristolEntry> _bristols = const [];
  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void initState() {
    super.initState();
    final d = widget.day;
    _day = DateTime(d.year, d.month, d.day);
    // Streams are subscribed once: handing StreamBuilder a new
    // stream on every build resubscribes endlessly.
    _subs.add(
      widget.repository.watchSymptoms().listen((rows) {
        if (mounted) setState(() => _symptoms = rows);
      }),
    );
    _subs.add(
      widget.repository.watchMedications().listen((rows) {
        if (mounted) setState(() => _medications = rows);
      }),
    );
    _subs.add(
      widget.repository.watchMeals().listen((rows) {
        if (mounted) setState(() => _meals = rows);
      }),
    );
    _subs.add(
      widget.repository.watchVitals().listen((rows) {
        if (mounted) setState(() => _vitals = rows);
      }),
    );
    _subs.add(
      widget.repository.watchPains().listen((rows) {
        if (mounted) setState(() => _pains = rows);
      }),
    );
    _subs.add(
      widget.repository.watchBristols().listen((rows) {
        if (mounted) setState(() => _bristols = rows);
      }),
    );
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  bool get _isToday {
    final now = DateTime.now();
    return _day.year == now.year &&
        _day.month == now.month &&
        _day.day == now.day;
  }

  void _shift(int days) =>
      setState(() => _day = _day.add(Duration(days: days)));

  bool _onDay(DateTime t) =>
      t.year == _day.year && t.month == _day.month && t.day == _day.day;

  List<SymptomEntry> get _daySymptoms => symptomEntriesForDay(_symptoms, _day);

  List<MedicationEntry> get _dayMedications =>
      _medications.where((e) => _onDay(e.timestamp)).toList();

  List<MealEntry> get _dayMeals =>
      _meals.where((e) => _onDay(e.timestamp)).toList();

  List<VitalsEntry> get _dayVitals =>
      _vitals.where((e) => _onDay(e.timestamp)).toList();

  List<PainEntry> get _dayPains =>
      _pains.where((e) => _onDay(e.timestamp)).toList();

  List<BristolEntry> get _dayBristols =>
      _bristols.where((e) => _onDay(e.timestamp)).toList();

  bool get _isEmpty =>
      _daySymptoms.isEmpty &&
      _dayMedications.isEmpty &&
      _dayMeals.isEmpty &&
      _dayVitals.isEmpty &&
      _dayPains.isEmpty &&
      _dayBristols.isEmpty;

  String _sourceLabel(AppStrings s, SymptomEntry entry) =>
      switch (symptomEntrySource(entry)) {
        SymptomEntrySource.manual => s.sourceManualLabel,
        SymptomEntrySource.checkIn => s.flareTitle,
        SymptomEntrySource.feelingWell => s.sourceFeelingWellLabel,
      };

  IconData _sourceIcon(SymptomEntry entry) =>
      switch (symptomEntrySource(entry)) {
        SymptomEntrySource.manual => Icons.healing,
        SymptomEntrySource.checkIn => Icons.check_circle_outline,
        SymptomEntrySource.feelingWell => Icons.sentiment_very_satisfied,
      };

  Future<void> _share() async {
    final spanish = context.appLanguage == AppLanguage.spanish;
    final displayName =
        await widget.repository.getSetting('patient_display_name') ?? '';
    if (!mounted) return;
    final model = buildDailyReportModel(
      displayName: displayName.trim(),
      day: _day,
      symptoms: _daySymptoms,
      medications: _dayMedications,
      meals: _dayMeals,
      vitals: _dayVitals,
      pains: _dayPains,
      bristols: _dayBristols,
      generatedAt: DateTime.now(),
      language: spanish ? ReportLanguage.spanish : ReportLanguage.english,
    );
    final bytes = await buildDoctorReportPdf(model);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DoctorReportPdfPage(
          bytes: bytes,
          title: context.strings.dailyReportTitle,
        ),
      ),
    );
  }

  Future<void> _remove(Future<void> Function() delete) async {
    if (!await confirmRemoveEntry(context) || !mounted) return;
    await delete();
  }

  Widget _actions({
    required VoidCallback onEdit,
    required Future<void> Function() delete,
  }) {
    final s = context.strings;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: s.logResultEditTitle,
          onPressed: onEdit,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: s.removeAction,
          onPressed: () => _remove(delete),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final symptoms = _daySymptoms;
    final ailments = symptoms.where((e) => e.severity > 0).toList();
    final worst = ailments.isEmpty
        ? 0
        : ailments.map((e) => e.severity).reduce((a, b) => a > b ? a : b);
    final meds = _dayMedications;
    final taken = meds.where((m) => m.status != 'skipped').length;
    final wellLogged = symptoms.any((e) => e.severity == 0);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.dailyReportTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: s.dailyShareAction,
            onPressed: _isEmpty ? null : _share,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: s.reportPreviousDay,
                  onPressed: () => _shift(-1),
                ),
                Text(
                  s.reportDayLabel(_day),
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  tooltip: s.reportNextDay,
                  onPressed: _isToday ? null : () => _shift(1),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isEmpty
                // Empty state (UI assessment, 2026-12-06): a bare
                // sentence on blank paper reads as an unfinished
                // screen. Zara, the same sentence, and the one
                // next action — log something, in the Log hub.
                // (The hub import cycles back through the log
                // pages, as log_flow and symptom_log_page already
                // do with each other.)
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const ZebraMascot(size: 64),
                          const SizedBox(height: AppSpacing.md),
                          Text(s.dailyReportEmpty, textAlign: TextAlign.center),
                          const SizedBox(height: AppSpacing.md),
                          FilledButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    LogHubPage(repository: widget.repository),
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 56),
                            ),
                            child: Text(s.makeFirstLog),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      pageBottomInset(context, 16),
                    ),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.dailySummaryTitle,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${s.dailySymptomsTitle}: ${ailments.length}'
                                '${ailments.isEmpty ? '' : ' · ${s.severityWord(worst)}'}',
                              ),
                              Text(
                                '${s.dailyMedicationsTitle}: '
                                '$taken ${s.takenChip.toLowerCase()} · '
                                '${meds.length - taken} ${s.skippedChip.toLowerCase()}',
                              ),
                              Text('${s.dailyMealsTitle}: ${_dayMeals.length}'),
                              Text('${s.dailyPainTitle}: ${_dayPains.length}'),
                              Text(
                                '${s.dailyBristolTitle}: ${_dayBristols.length}',
                              ),
                              if (wellLogged) Text(s.feelingWellAction),
                            ],
                          ),
                        ),
                      ),
                      if (symptoms.isNotEmpty) ...[
                        _sectionTitle(s.dailySymptomsTitle),
                        for (final entry in symptoms)
                          ListTile(
                            leading: Icon(_sourceIcon(entry)),
                            title: Text(symptomDisplayName(s, entry)),
                            subtitle: Text(
                              '${formatLogTime(entry.timestamp)} · '
                              '${symptomSeverityLine(s, entry)} · '
                              '${_sourceLabel(s, entry)}'
                              '${entry.notes.isEmpty ? '' : '\n${entry.notes}'}'
                              '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                            ),
                            trailing: _actions(
                              onEdit: () => editSymptomEntry(
                                context,
                                repository: widget.repository,
                                entry: entry,
                              ),
                              delete: () =>
                                  widget.repository.deleteSymptom(entry.id),
                            ),
                          ),
                      ],
                      if (meds.isNotEmpty) ...[
                        _sectionTitle(s.dailyMedicationsTitle),
                        for (final entry in meds)
                          ListTile(
                            leading: const Icon(Icons.medication),
                            title: Text(
                              entry.dose.isEmpty
                                  ? entry.name
                                  : '${entry.name} · ${entry.dose}',
                            ),
                            subtitle: Text(
                              '${formatLogTime(entry.timestamp)} · '
                              '${entry.status == 'skipped' ? s.skippedChip : s.takenChip}'
                              '${entry.notes.isEmpty ? '' : '\n${entry.notes}'}'
                              '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                            ),
                            trailing: _actions(
                              onEdit: () => editMedicationEntry(
                                context,
                                repository: widget.repository,
                                entry: entry,
                              ),
                              delete: () =>
                                  widget.repository.deleteMedication(entry.id),
                            ),
                          ),
                      ],
                      if (_dayMeals.isNotEmpty) ...[
                        _sectionTitle(s.dailyMealsTitle),
                        for (final entry in _dayMeals)
                          ListTile(
                            leading: const Icon(Icons.restaurant),
                            title: Text(entry.mealType),
                            subtitle: Text(
                              '${formatLogTime(entry.timestamp)} · '
                              '${entry.foods.join(', ')}'
                              '${entry.notes.isEmpty ? '' : '\n${entry.notes}'}'
                              '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                            ),
                            trailing: _actions(
                              onEdit: () => editMealEntry(
                                context,
                                repository: widget.repository,
                                entry: entry,
                              ),
                              delete: () =>
                                  widget.repository.deleteMeal(entry.id),
                            ),
                          ),
                      ],
                      if (_dayVitals.isNotEmpty) ...[
                        _sectionTitle(s.dailyVitalsTitle),
                        for (final entry in _dayVitals)
                          ListTile(
                            leading: const Icon(Icons.favorite_outline),
                            title: Text(
                              [
                                if (entry.heartRate != null)
                                  '${entry.heartRate} bpm',
                                if (entry.systolic != null &&
                                    entry.diastolic != null)
                                  '${entry.systolic}/${entry.diastolic} mmHg',
                              ].join(' · '),
                            ),
                            subtitle: Text(
                              '${formatLogTime(entry.timestamp)} · '
                              '${entry.position}'
                              '${entry.notes.isEmpty ? '' : '\n${entry.notes}'}'
                              '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                            ),
                            trailing: _actions(
                              onEdit: () => editVitalsEntry(
                                context,
                                repository: widget.repository,
                                entry: entry,
                              ),
                              delete: () =>
                                  widget.repository.deleteVitals(entry.id),
                            ),
                          ),
                      ],
                      if (_dayPains.isNotEmpty) ...[
                        _sectionTitle(s.dailyPainTitle),
                        for (final entry in _dayPains)
                          ListTile(
                            leading: const Icon(Icons.favorite),
                            title: Text(s.painLevelLine(entry.level)),
                            subtitle: Text(
                              '${formatLogTime(entry.timestamp)} · '
                              '${s.painLevelDescription(entry.level)}'
                              '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                            ),
                            trailing: _actions(
                              onEdit: () => editPainEntry(
                                context,
                                repository: widget.repository,
                                entry: entry,
                              ),
                              delete: () =>
                                  widget.repository.deletePain(entry.id),
                            ),
                          ),
                      ],
                      if (_dayBristols.isNotEmpty) ...[
                        _sectionTitle(s.dailyBristolTitle),
                        for (final entry in _dayBristols)
                          ListTile(
                            leading: const Icon(Icons.wc),
                            title: Text(
                              s.bristolTypeLine(entry.type, entry.color),
                            ),
                            subtitle: Text(
                              '${formatLogTime(entry.timestamp)} · '
                              '${s.bristolTypeDescription(entry.type)}'
                              '${s.correctionLines(entry.corrections).isEmpty ? '' : '\n${s.correctionLines(entry.corrections)}'}',
                            ),
                            trailing: _actions(
                              onEdit: () => editBristolEntry(
                                context,
                                repository: widget.repository,
                                entry: entry,
                              ),
                              delete: () =>
                                  widget.repository.deleteBristol(entry.id),
                            ),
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
