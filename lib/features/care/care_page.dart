import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../theme.dart';
import '../evidence/doctor_report.dart';
import '../evidence/doctor_report_pdf.dart';
import '../evidence/fhir_export_service.dart';
import 'backup_section.dart';
import 'doctor_report_pdf_page.dart';

enum _ExportFormat { doctorReport, fhirJson }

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
  List<SymptomEntry> _lastSymptoms = const [];
  List<MealEntry> _lastMeals = const [];
  List<PatternFinding> _lastFindings = const [];

  Future<void> _buildExport() async {
    setState(() => _busy = true);
    final symptoms = await widget.repository.symptoms();
    final meals = await widget.repository.meals();
    final medications = await widget.repository.medications();
    final findings = PatternDetector().detect(symptoms: symptoms, meals: meals);
    final now = DateTime.now();
    _lastSymptoms = symptoms;
    _lastMeals = meals;
    _lastFindings = findings;

    String result;
    if (_format == _ExportFormat.doctorReport) {
      result = buildDoctorReport(
        displayName: 'Me',
        symptoms: symptoms,
        meals: meals,
        findings: findings,
        generatedAt: now,
      );
    } else {
      result = const FhirExportService().buildBundleJson(
        symptoms: symptoms,
        meals: meals,
        medications: medications,
        findings: findings,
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
      SnackBar(
        content: Text(
          _format == _ExportFormat.doctorReport
              ? 'Doctor Report copied to clipboard.'
              : 'FHIR R4 JSON export copied to clipboard.',
        ),
      ),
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
          'Build an evidence export on this device for your care team. '
          'Choose between a Doctor Report (Markdown summary) or a '
          'standard FHIR R4 JSON collection bundle. The FHIR bundle is '
          'de-identified: the patient is listed only as '
          '"zebra-guardian-user".',
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<_ExportFormat>(
          segments: const [
            ButtonSegment(
              value: _ExportFormat.doctorReport,
              label: Text('Doctor Report'),
              icon: Icon(Icons.description_outlined),
            ),
            ButtonSegment(
              value: _ExportFormat.fhirJson,
              label: Text('FHIR R4 JSON'),
              icon: Icon(Icons.code),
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
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : _buildExport,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  _format == _ExportFormat.doctorReport
                      ? 'Build Doctor Report'
                      : 'Generate FHIR R4 Bundle',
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
