import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/evidence/doctor_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/evidence/fhir_export_service.dart';
import 'package:zebra_guardian/features/evidence/report_language.dart';
import 'package:zebra_guardian/features/evidence/research_export_service.dart';

/// Demo export stamps (2026-11-10). Artifacts generated from the
/// demo dataset leave the device (share sheet, PDF, clipboard),
/// so they must say they are demo data. The doctor report (text
/// and PDF model), the FHIR bundle, and the data quality report
/// carry the stamp when built with demoData: true, and are
/// byte-identical to before without it. The research CSV is a
/// machine format and deliberately carries no stamp.
void main() {
  final symptoms = [
    SymptomEntry(
      id: 's1',
      timestamp: DateTime.utc(2026, 11, 9, 9),
      symptom: 'Bloating',
      severity: 4,
    ),
  ];
  final at = DateTime.utc(2026, 11, 9, 12);

  group('doctor report text', () {
    test('demo banner present only when requested, in the report language', () {
      final demo = buildDoctorReport(
        displayName: 'Me',
        symptoms: symptoms,
        meals: const [],
        findings: const [],
        generatedAt: at,
        demoData: true,
      );
      expect(demo, contains(ReportStrings.en.demoDataBanner));

      final plain = buildDoctorReport(
        displayName: 'Me',
        symptoms: symptoms,
        meals: const [],
        findings: const [],
        generatedAt: at,
      );
      expect(plain, isNot(contains(ReportStrings.en.demoDataBanner)));

      final es = buildDoctorReport(
        displayName: 'Me',
        symptoms: symptoms,
        meals: const [],
        findings: const [],
        generatedAt: at,
        language: ReportLanguage.spanish,
        demoData: true,
      );
      expect(es, contains(ReportStrings.es.demoDataBanner));
    });
  });

  group('doctor report PDF model', () {
    test('the banner is the first overview line in demo', () {
      final model = buildDoctorReportModel(
        displayName: 'Me',
        symptoms: symptoms,
        meals: const [],
        findings: const [],
        generatedAt: at,
        demoData: true,
      );
      expect(model.overviewLines.first, ReportStrings.en.demoDataBanner);

      final plain = buildDoctorReportModel(
        displayName: 'Me',
        symptoms: symptoms,
        meals: const [],
        findings: const [],
        generatedAt: at,
      );
      expect(
        plain.overviewLines,
        isNot(contains(ReportStrings.en.demoDataBanner)),
      );
    });
  });

  group('FHIR bundle', () {
    List<dynamic> tagsOf(Map<String, dynamic> bundle) =>
        ((bundle['meta'] as Map<String, dynamic>)['tag'] as List?) ?? const [];

    test('demo tag rides the bundle meta only in demo', () {
      const service = FhirExportService();
      final demo = service.buildBundle(
        symptoms: symptoms,
        meals: const [],
        medications: const [],
        vitals: const [],
        findings: const [],
        generatedAt: at,
        demoData: true,
      );
      expect(
        tagsOf(demo).any((t) => (t as Map)['code'] == 'demo-data'),
        isTrue,
      );

      final plain = service.buildBundle(
        symptoms: symptoms,
        meals: const [],
        medications: const [],
        vitals: const [],
        findings: const [],
        generatedAt: at,
      );
      expect(
        tagsOf(plain).any((t) => (t as Map)['code'] == 'demo-data'),
        isFalse,
      );
    });

    test('the JSON entry point carries the tag even with no timestamp', () {
      const service = FhirExportService();
      final json = service.buildBundleJson(
        symptoms: symptoms,
        meals: const [],
        medications: const [],
        vitals: const [],
        findings: const [],
        demoData: true,
      );
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(
        tagsOf(decoded).any((t) => (t as Map)['code'] == 'demo-data'),
        isTrue,
      );
    });
  });

  group('research exports', () {
    test('data quality report carries the demo line only in demo', () {
      const service = ResearchExportService();
      final demo = service.buildDataQualityReport(
        symptoms: symptoms,
        meals: const [],
        medications: const [],
        vitals: const [],
        findingsCount: 0,
        fhirResourceCounts: const {},
        generatedAt: at,
        demoData: true,
      );
      expect(demo, contains('DEMO DATA'));

      final plain = service.buildDataQualityReport(
        symptoms: symptoms,
        meals: const [],
        medications: const [],
        vitals: const [],
        findingsCount: 0,
        fhirResourceCounts: const {},
        generatedAt: at,
      );
      expect(plain, isNot(contains('DEMO DATA')));
    });

    test('research CSV is never stamped (machine format, by design)', () {
      const service = ResearchExportService();
      final csv = service.buildResearchCsv(
        symptoms: symptoms,
        meals: const [],
        medications: const [],
        vitals: const [],
      );
      expect(csv, contains('record_type'));
      expect(csv, isNot(contains('DEMO')));
    });
  });
}
