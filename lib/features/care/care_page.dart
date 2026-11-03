import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../theme.dart';
import '../billing/entitlement.dart';
import '../billing/plus_page.dart';
import '../evidence/doctor_report.dart';
import '../evidence/doctor_report_pdf.dart';
import '../evidence/fhir_export_service.dart';
import '../evidence/research_export_service.dart';
import 'backup_section.dart';
import 'doctor_report_pdf_page.dart';

enum _ExportFormat { doctorReport, fhirJson, researchCsv, dataQuality }

EvidenceExportKind _kindFor(_ExportFormat format) => switch (format) {
      _ExportFormat.doctorReport => EvidenceExportKind.doctorReport,
      _ExportFormat.fhirJson => EvidenceExportKind.fhir,
      _ExportFormat.researchCsv => EvidenceExportKind.researchCsv,
      _ExportFormat.dataQuality => EvidenceExportKind.dataQuality,
    };

/// Care: the care team evidence layer. Generates the Doctor Report or
/// FHIR R4 JSON export from the local store completely on-device.
class CarePage extends StatefulWidget {
  const CarePage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  _ExportFormat _format = _ExportFormat.doctorReport;
  String? _output;
  bool _busy = false;
  Entitlement _entitlement = const Entitlement();

  @override
  void initState() {
    super.initState();
    widget.repository.getSetting(kEntitlementTierKey).then((tier) {
      if (!mounted) return;
      setState(() {
        _entitlement = Entitlement(tier: EntitlementTier.fromStorage(tier));
      });
    });
  }

  bool get _formatLocked => !canUseExport(_entitlement, _kindFor(_format));

  Future<void> _openPlus() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlusPage(repository: widget.repository),
      ),
    );
    final tier = await widget.repository.getSetting(kEntitlementTierKey);
    if (!mounted) return;
    setState(() {
      _entitlement = Entitlement(tier: EntitlementTier.fromStorage(tier));
    });
  }
  List<SymptomEntry> _lastSymptoms = const [];
  List<MealEntry> _lastMeals = const [];
  List<PatternFinding> _lastFindings = const [];

  String get _formatLabel => switch (_format) {
        _ExportFormat.doctorReport => 'Doctor Report',
        _ExportFormat.fhirJson => 'FHIR R4 JSON export',
        _ExportFormat.researchCsv => 'Research CSV',
        _ExportFormat.dataQuality => 'Data Quality Report',
      };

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
    final findings = PatternDetector().detect(symptoms: symptoms, meals: meals);
    final now = DateTime.now();
    _lastSymptoms = symptoms;
    _lastMeals = meals;
    _lastFindings = findings;

    String result;
    switch (_format) {
      case _ExportFormat.doctorReport:
        result = buildDoctorReport(
          displayName: 'Me',
          symptoms: symptoms,
          meals: meals,
          findings: findings,
          generatedAt: now,
        );
      case _ExportFormat.fhirJson:
        result = const FhirExportService().buildBundleJson(
          symptoms: symptoms,
          meals: meals,
          medications: medications,
          vitals: vitals,
          findings: findings,
          generatedAt: now,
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
              (entry as Map<String, dynamic>)['resource'] as Map<String, dynamic>;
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
      displayName: 'Me',
      symptoms: _lastSymptoms,
      meals: _lastMeals,
      findings: _lastFindings,
      generatedAt: DateTime.now(),
    );
    final bytes = await buildDoctorReportPdf(model);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DoctorReportPdfPage(bytes: bytes)),
    );
  }

  void _copyToClipboard() {
    final output = _output;
    if (output == null) return;
    Clipboard.setData(ClipboardData(text: output));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$_formatLabel copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('Care Team Evidence', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Build an evidence export on this device for your care team '
          'or a research team. Doctor Report is a readable summary. '
          'FHIR R4 is the standard bundle, now including vitals. '
          'Research CSV is a de-identified tidy table with no note '
          'text. Data Quality measures coverage and completeness. '
          'Every export is de-identified: the patient is listed only '
          'as "zebra-guardian-user".',
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<_ExportFormat>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: _ExportFormat.doctorReport,
              label: Text('Report'),
              icon: Icon(Icons.description_outlined),
            ),
            ButtonSegment(
              value: _ExportFormat.fhirJson,
              label: Text('FHIR R4'),
              icon: Icon(Icons.code),
            ),
            ButtonSegment(
              value: _ExportFormat.researchCsv,
              label: Text('CSV'),
              icon: Icon(Icons.table_chart_outlined),
            ),
            ButtonSegment(
              value: _ExportFormat.dataQuality,
              label: Text('Quality'),
              icon: Icon(Icons.fact_check_outlined),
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
        const SizedBox(height: AppSpacing.md),
        if (_formatLocked)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'This export is a Plus feature. The Doctor Report '
                    'stays free; FHIR R4, Research CSV, and Data '
                    'Quality are part of Plus.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: _openPlus,
                    icon: const Icon(Icons.lock_open_outlined),
                    label: const Text('See Zebra Guardian Plus'),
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
                  _formatLocked ? 'Unlock $_formatLabel with Plus' : 'Build $_formatLabel',
                ),
              ),
            ),
            if (_output != null) ...[
              const SizedBox(width: AppSpacing.sm),
              IconButton.filledTonal(
                icon: const Icon(Icons.copy),
                tooltip: 'Copy to clipboard',
                onPressed: _copyToClipboard,
              ),
              if (_format == _ExportFormat.doctorReport) ...[
                const SizedBox(width: AppSpacing.sm),
                IconButton.filledTonal(
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  tooltip: 'Printable PDF',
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
        BackupSection(repository: widget.repository),
      ],
    );
  }
}
