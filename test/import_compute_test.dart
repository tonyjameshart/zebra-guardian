import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:zebra_guardian/features/import/ekg_parser.dart';
import 'package:zebra_guardian/features/import/pdf_text.dart';

/// Import parsing on a worker isolate (code-review H3): the PDF
/// extractor and the EKG parser are the two CPU-bound steps the
/// import page moves behind compute(), so the UI isolate stays free
/// and the busy spinner can animate. These tests prove the isolate
/// path returns exactly what the direct call returns.
void main() {
  test('extractPdfLines runs on a worker isolate and reads the text',
      () async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(build: (_) => pw.Text('Ventricular Rate: 72 bpm')),
    );
    final bytes = await doc.save();
    final direct = await extractPdfLines(bytes);
    final viaCompute = await compute(extractPdfLines, bytes);
    expect(viaCompute, direct);
    // The pdf package emits each word as its own positioned show
    // operation, so the extractor returns one word per line; the
    // text itself is fully recovered, in order.
    expect(viaCompute.join(' '), contains('Ventricular Rate: 72 bpm'));
  });

  test('parseEkgReport runs on a worker isolate and keeps its fields',
      () async {
    const lines = [
      'ECG Report',
      'Date: 12/03/2026',
      'Ventricular Rate: 72 bpm',
      'PR Interval: 164 ms',
      'QRS Duration: 92 ms',
      'QTc: 428 ms',
      'QRS Axis: 45 degrees',
      'Interpretation:',
      'Normal sinus rhythm',
      'Normal ECG',
    ];
    final direct = parseEkgReport(lines);
    final viaCompute = await compute(parseEkgReport, lines);
    expect(viaCompute?.heartRateBpm, direct?.heartRateBpm);
    expect(viaCompute?.heartRateBpm, 72);
    expect(viaCompute?.prIntervalMs, 164);
    expect(viaCompute?.qtcIntervalMs, 428);
    expect(viaCompute?.axisDegrees, 45);
    expect(viaCompute?.rhythm, 'Normal sinus rhythm');
    expect(viaCompute?.documentDate, DateTime(2026, 12, 3));
  });
}
