import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/core/patterns/episode_summary.dart';
import 'package:zebra_guardian/features/evidence/doctor_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/evidence/report_language.dart';

/// The Doctor Report's Yao sections (v25, Q12.4 + Q12.6): confirmed
/// episodes with the episode-layer summary, and the medication
/// trial history covering episode trials and standalone trials.
void main() {
  final episode = FlareEpisode(
    id: 'ep-1',
    packId: 'yao',
    startedAt: DateTime(2026, 1, 3),
    endedAt: DateTime(2026, 1, 5, 23, 59),
    status: FlareEpisode.kStatusConfirmed,
    origin: FlareEpisode.kOriginUser,
    notes: '',
    createdAt: DateTime(2026, 1, 3),
    updatedAt: DateTime(2026, 1, 3),
  );
  final linked = EpisodeMedResponse(
    id: 'r-1',
    episodeId: 'ep-1',
    medicationName: 'Febuxostat',
    dose: '40 mg',
    verdict: EpisodeMedResponse.kVerdictHelped,
    notes: '',
    recordedAt: DateTime(2026, 1, 4),
    createdAt: DateTime(2026, 1, 4),
  );
  final standalone = EpisodeMedResponse(
    id: 'r-2',
    medicationName: 'Prednisone',
    dose: '',
    verdict: EpisodeMedResponse.kVerdictWorse,
    notes: 'kept me awake',
    recordedAt: DateTime(2026, 2, 1),
    createdAt: DateTime(2026, 2, 1),
  );
  final summary = summarizeEpisodes(
    episodes: [episode],
    meals: const [],
    responses: [linked, standalone],
  );

  String report(ReportLanguage language) => buildDoctorReport(
        displayName: 'Me',
        symptoms: const [],
        meals: const [],
        findings: const [],
        generatedAt: DateTime(2026, 2, 2),
        language: language,
        flareEpisodes: [episode],
        medResponses: [linked, standalone],
        episodeSummary: summary,
      );

  test('English markdown carries the episode and trial sections', () {
    final text = report(ReportLanguage.english);
    expect(text, contains('## Yao syndrome: episodes'));
    expect(text, contains('Confirmed episodes: 1'));
    expect(text, contains('2026-01-03 to 2026-01-05 (3 days)'));
    expect(text, contains('## Medication trial history'));
    // Linked trial marked with its episode's dates; standalone
    // marked as outside episodes.
    expect(
      text,
      contains('Febuxostat 40 mg — helped — 2026-01-04 — 2026-01-03 to 2026-01-05 (3 days)'),
    );
    expect(text, contains('Prednisone — made it worse — 2026-02-01 — outside episodes'));
    expect(text, contains('kept me awake'));
  });

  test('Spanish markdown translates the framing, never the data', () {
    final text = report(ReportLanguage.spanish);
    expect(text, contains('## Síndrome de Yao: episodios'));
    expect(text, contains('Episodios confirmados: 1'));
    expect(text, contains('## Historial de pruebas de medicación'));
    expect(text, contains('Febuxostat 40 mg — ayudó'));
    expect(text, contains('fuera de los episodios'));
  });

  test('the PDF model carries the sections; Both joins the titles', () {
    final en = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: const [],
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 2, 2),
      flareEpisodes: [episode],
      medResponses: [linked, standalone],
      episodeSummary: summary,
    );
    expect(en.yaoTitle, 'Yao syndrome: episodes');
    expect(en.yaoLines.first, 'Confirmed episodes: 1');
    expect(en.yaoTrialLines, hasLength(2));

    final both = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: const [],
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 2, 2),
      language: ReportLanguage.both,
      flareEpisodes: [episode],
      medResponses: [linked, standalone],
      episodeSummary: summary,
    );
    expect(both.yaoTitle, contains(' / '));
    expect(both.yaoLines.length, en.yaoLines.length * 2);
  });

  test('no episodes and no trials means no Yao sections', () {
    final text = buildDoctorReport(
      displayName: 'Me',
      symptoms: const [],
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 2, 2),
    );
    expect(text, isNot(contains('Yao')));
    final model = buildDoctorReportModel(
      displayName: 'Me',
      symptoms: const [],
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 2, 2),
    );
    expect(model.yaoLines, isEmpty);
    expect(model.yaoTrialLines, isEmpty);
  });
}
