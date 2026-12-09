import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../evidence/doctor_report_pdf.dart';
import '../evidence/report_language.dart';
import '../evidence/visit_summary.dart';
import 'doctor_report_pdf_page.dart';

/// The patient's own questions for the next visit, kept in the
/// settings table as a JSON list so they survive app restarts and
/// are there when the summary is shared.
const kVisitPrepQuestionsKey = 'visitPrepQuestions';

/// Visit prep (owner order, 2026-12-07: "let's borrow" —
/// Novellia's appointment-prep flow): what changed in the last
/// 14 days, the one pattern worth mentioning, and the patient's
/// own questions — with a one-page visit summary to share or
/// print, rendered through the Doctor Report's model and PDF
/// builder (one report format in the app, not two). Lives in
/// Care, next to the Doctor Report, because it is the
/// clinician-facing half of the same job: walk into the
/// appointment ready.
class VisitPrepPage extends StatefulWidget {
  const VisitPrepPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<VisitPrepPage> createState() => _VisitPrepPageState();
}

class _VisitPrepPageState extends State<VisitPrepPage> {
  List<SymptomEntry> _symptoms = const [];
  List<MedicationEntry> _medications = const [];
  List<MealEntry> _meals = const [];
  List<String> _questions = const [];
  String _displayName = '';
  final List<StreamSubscription<dynamic>> _subs = [];
  final _questionController = TextEditingController();

  /// Report window (Flair borrow, 2026-12-07): 14 days by
  /// default, 30 when the visit covers a longer stretch.
  int _windowDays = visitSummaryWindowDays;

  @override
  void initState() {
    super.initState();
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
      widget.repository.watchSetting('patient_display_name').listen((raw) {
        if (mounted) setState(() => _displayName = (raw ?? '').trim());
      }),
    );
    _subs.add(
      widget.repository.watchSetting(kVisitPrepQuestionsKey).listen((raw) {
        if (!mounted) return;
        setState(() => _questions = _decodeQuestions(raw));
      }),
    );
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _questionController.dispose();
    super.dispose();
  }

  static List<String> _decodeQuestions(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.whereType<String>().toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveQuestions(List<String> questions) async {
    await widget.repository.setSetting(
      kVisitPrepQuestionsKey,
      jsonEncode(questions),
    );
  }

  Future<void> _addQuestion() async {
    final text = _questionController.text.trim();
    if (text.isEmpty) return;
    _questionController.clear();
    await _saveQuestions([..._questions, text]);
  }

  Future<void> _removeQuestion(int index) async {
    final next = [..._questions]..removeAt(index);
    await _saveQuestions(next);
  }

  DoctorReportModel _model(AppStrings s) {
    final spanish = context.appLanguage == AppLanguage.spanish;
    // The pattern line is windowed like everything else on the
    // page: the visit is about this window, not all history.
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final start = startOfToday.subtract(Duration(days: _windowDays - 1));
    bool inWindow(DateTime t) =>
        !t.isBefore(start) &&
        t.isBefore(startOfToday.add(const Duration(days: 1)));
    return buildVisitSummaryModel(
      displayName: _displayName,
      symptoms: _symptoms,
      medications: _medications,
      meals: _meals,
      findings: PatternDetector().detect(
        symptoms: _symptoms.where((e) => inWindow(e.timestamp)).toList(),
        meals: _meals.where((m) => inWindow(m.timestamp)).toList(),
      ),
      questions: _questions,
      generatedAt: now,
      language: spanish ? ReportLanguage.spanish : ReportLanguage.english,
      windowDays: _windowDays,
    );
  }

  bool get _isEmpty =>
      _symptoms.isEmpty &&
      _medications.isEmpty &&
      _meals.isEmpty &&
      _questions.isEmpty;

  Future<void> _share(AppStrings s) async {
    final bytes = await buildDoctorReportPdf(_model(s));
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            DoctorReportPdfPage(bytes: bytes, title: s.visitPrepTitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final model = _model(s);
    return Scaffold(
      appBar: AppBar(title: Text(s.visitPrepTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, pageBottomInset(context, 16)),
        children: [
          Text(s.visitPrepIntro(_windowDays)),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: visitSummaryWindowDays,
                label: Text(s.reportWindow14),
              ),
              ButtonSegment(
                value: visitSummaryWindowDaysLong,
                label: Text(s.reportWindow30),
              ),
            ],
            selected: {_windowDays},
            onSelectionChanged: (selected) {
              setState(() => _windowDays = selected.first);
            },
            style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          ),
          const SizedBox(height: 12),
          if (_isEmpty)
            Text(s.visitPrepEmpty(_windowDays))
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.visitPrepWhatChanged,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final line in model.digestLines) Text('• $line'),
                    const SizedBox(height: 8),
                    for (final line in model.overviewLines) Text('• $line'),
                    const SizedBox(height: 8),
                    for (final line in model.patternLines) Text('• $line'),
                    if (model.statLines.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(model.statsTitle, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      for (final line in model.statLines) Text('• $line'),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(s.visitPrepQuestionsTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_questions.isEmpty) Text(s.visitPrepNoQuestions),
          for (var i = 0; i < _questions.length; i++)
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(_questions[i]),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: s.removeAction,
                onPressed: () => _removeQuestion(i),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _questionController,
                  decoration: InputDecoration(
                    labelText: s.visitPrepQuestionHint,
                  ),
                  onSubmitted: (_) => _addQuestion(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _addQuestion,
                child: Text(s.visitPrepAddQuestion),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _isEmpty ? null : () => _share(s),
            icon: const Icon(Icons.share_outlined),
            label: Text(s.visitPrepShareAction),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
        ],
      ),
    );
  }
}
