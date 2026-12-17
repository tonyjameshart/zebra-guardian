import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/backup/backup_service.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/documents/document_store.dart';
import 'package:zebra_guardian/core/models/document_record.dart';
import 'package:zebra_guardian/features/import/document_review_page.dart';
import 'package:zebra_guardian/features/import/ekg_parser.dart';

/// Document import (owner request, 2026-12-04): PDF reports —
/// EKGs first — import with the original stored, the text
/// extracted, and the machine-read fields parsed for the user's
/// review. The review rule under test throughout: parsed values
/// become record only when the user confirms on the review
/// screen; before that, the store holds nothing.

/// A GE-style machine report, as the PDF text extractor would
/// hand its lines over.
const geLines = [
  'General Hospital — Cardiology',
  'ECG Report',
  'Date: 12/03/2026',
  'Ventricular Rate: 72 bpm',
  'Atrial Rate: 72 bpm',
  'PR Interval: 164 ms',
  'QRS Duration: 92 ms',
  'QT Interval: 380 ms',
  'QTc: 428 ms',
  'P Axis: 52 degrees',
  'QRS Axis: 45 degrees',
  'T Axis: 38 degrees',
  'Interpretation:',
  'Normal sinus rhythm',
  'Normal ECG',
  'Confirmed by: J. Smith, MD',
];

/// A Philips-style report: abbreviated labels, a combined QT/QTc
/// line, no interpretation header.
const philipsLines = [
  '12-Lead ECG',
  'Vent. Rate 68 BPM',
  'PR Interval 158 ms',
  'QRS Duration 88 ms',
  'QT/QTc 392/418 ms',
  'QRS Axis 61',
  'Sinus bradycardia',
  '*** Abnormal ECG ***',
];

void main() {
  group('EKG parser', () {
    test('reads a GE-style measurement block end to end', () {
      final ekg = parseEkgReport(geLines);
      expect(ekg, isNotNull);
      expect(ekg!.heartRateBpm, 72);
      expect(ekg.prIntervalMs, 164);
      expect(ekg.qrsDurationMs, 92);
      expect(ekg.qtcIntervalMs, 428);
      expect(ekg.axisDegrees, 45);
      expect(ekg.rhythm, 'Normal sinus rhythm');
      expect(ekg.interpretation, 'Normal sinus rhythm\nNormal ECG');
      expect(ekg.documentDate, DateTime(2026, 12, 3));
    });

    test('reads abbreviated labels and a combined QT/QTc line', () {
      final ekg = parseEkgReport(philipsLines);
      expect(ekg, isNotNull);
      expect(ekg!.heartRateBpm, 68);
      expect(ekg.prIntervalMs, 158);
      expect(ekg.qrsDurationMs, 88);
      expect(ekg.qtcIntervalMs, 418);
      expect(ekg.axisDegrees, 61);
      expect(ekg.rhythm, 'Sinus bradycardia');
      expect(ekg.interpretation, contains('Abnormal ECG'));
      expect(ekg.documentDate, isNull);
    });

    test('a lab report is not an EKG', () {
      expect(
        parseEkgReport(const [
          'Complete Blood Count',
          'WBC 5.4',
          'Hemoglobin 13.1',
          'Date: 12/01/2026',
        ]),
        isNull,
      );
      expect(parseEkgReport(const []), isNull);
    });

    test('an EKG with a sparse block keeps missing fields null', () {
      final ekg = parseEkgReport(const [
        'ECG',
        'Heart Rate: 81 bpm',
      ]);
      expect(ekg, isNotNull);
      expect(ekg!.heartRateBpm, 81);
      expect(ekg.prIntervalMs, isNull);
      expect(ekg.qtcIntervalMs, isNull);
      expect(ekg.rhythm, isNull);
    });
  });

  group('document repository and store', () {
    test('a confirmed record round-trips with every field',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = LogRepository(db).documentRepository;

      expect(await repository.documents(), isEmpty);
      await repository.addDocument(
        DocumentRecord(
          id: 'doc1',
          kind: DocumentRecord.kindEkg,
          title: 'EKG — December',
          sourceName: 'ecg-dec.pdf',
          fileName: 'doc1.pdf',
          byteSize: 12345,
          importedAt: DateTime(2026, 12, 4, 9, 30),
          extractedText: 'QTc: 428 ms',
          documentDate: DateTime(2026, 12, 3),
          heartRateBpm: 72,
          rhythm: 'Normal sinus rhythm',
          prIntervalMs: 164,
          qrsDurationMs: 92,
          qtcIntervalMs: 428,
          axisDegrees: 45,
          interpretation: 'Normal sinus rhythm\nNormal ECG',
        ),
      );

      final docs = await repository.documents();
      expect(docs, hasLength(1));
      final doc = docs.single;
      expect(doc.kind, DocumentRecord.kindEkg);
      expect(doc.title, 'EKG — December');
      expect(doc.sourceName, 'ecg-dec.pdf');
      expect(doc.byteSize, 12345);
      expect(doc.documentDate, DateTime(2026, 12, 3));
      expect(doc.heartRateBpm, 72);
      expect(doc.rhythm, 'Normal sinus rhythm');
      expect(doc.prIntervalMs, 164);
      expect(doc.qrsDurationMs, 92);
      expect(doc.qtcIntervalMs, 428);
      expect(doc.axisDegrees, 45);
      expect(doc.interpretation, contains('Normal ECG'));
      expect(doc.extractedText, contains('QTc'));

      await repository.deleteDocument('doc1');
      expect(await repository.documents(), isEmpty);
    });

    test('a document survives an encrypted backup round-trip',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = LogRepository(db);
      final dir = await Directory.systemTemp.createTemp('zg-bak1');
      addTearDown(() => dir.delete(recursive: true));
      final store = DocumentStore(documentsDir: () async => dir);
      final pdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 9, 9]);
      await store.savePdf('doc1', pdfBytes);
      await repository.documentRepository.addDocument(
        DocumentRecord(
          id: 'doc1',
          kind: DocumentRecord.kindEkg,
          title: 'EKG — December',
          sourceName: 'ecg-dec.pdf',
          fileName: 'doc1.pdf',
          byteSize: pdfBytes.length,
          importedAt: DateTime(2026, 12, 4, 9, 30),
          extractedText: 'QTc: 428 ms',
          heartRateBpm: 72,
          qtcIntervalMs: 428,
        ),
      );

      const service = BackupService();
      final backup = await service.exportBackup(
        repository,
        'correct horse',
        documentStore: store,
      );

      // Restore into a fresh store and a fresh documents folder.
      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final repository2 = LogRepository(db2);
      final dir2 = await Directory.systemTemp.createTemp('zg-bak2');
      addTearDown(() => dir2.delete(recursive: true));
      final store2 = DocumentStore(documentsDir: () async => dir2);
      await service.importBackup(
        repository2,
        backup,
        'correct horse',
        documentStore: store2,
      );

      final docs = await repository2.documentRepository.documents();
      expect(docs, hasLength(1));
      expect(docs.single.title, 'EKG — December');
      expect(docs.single.qtcIntervalMs, 428);
      expect(await store2.bytesFor('doc1.pdf'), pdfBytes);
    });

    test('the store keeps the original bytes exactly', () async {
      final dir = await Directory.systemTemp.createTemp('zg-docs');
      addTearDown(() => dir.delete(recursive: true));
      final store = DocumentStore(documentsDir: () async => dir);
      final bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 1, 2, 3]);

      final file = await store.savePdf('doc9', bytes);
      expect(file, isNotNull);
      expect(await file!.readAsBytes(), isNot(bytes)); // encrypted at rest (C1)
      expect(await store.bytesFor('doc9.pdf'), bytes);

      await store.deleteFile('doc9.pdf');
      expect(await store.fileFor('doc9.pdf'), isNull);
    });
  });

  group('document review page', () {
    Finder fieldByLabel(String label) => find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.labelText == label,
        );

    /// Opens the review page as a pushed route, the way the
    /// import flow opens it in the app (a root-hosted page's
    /// self-pop never settles in tests, and scrollUntilVisible's
    /// drag can stall on the page's nested text scroll view —
    /// the save button is reached by jumping the list instead).
    Future<void> openReview(
      WidgetTester tester, {
      required LogRepository repository,
      required ImportedPdfDraft draft,
      required DocumentStore store,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (hostContext) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(hostContext).push(
                    MaterialPageRoute<bool>(
                      builder: (_) => DocumentReviewPage(
                        repository: repository,
                        draft: draft,
                        documentStore: store,
                      ),
                    ),
                  ),
                  child: const Text('Open review'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open review'));
      await tester.pumpAndSettle();
    }

    Future<void> tapSave(WidgetTester tester) async {
      final saveButton = find.widgetWithText(FilledButton, 'Save');
      // Step the lazy list down from the top until the Save
      // button is built (the stepped pattern the symptom
      // multi-select tests use; a single jump to the max extent
      // left the button unbuilt).
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(0);
      await tester.pump();
      for (var i = 0; i < 40 && saveButton.evaluate().isEmpty; i++) {
        position.jumpTo(position.pixels + 300);
        await tester.pump();
      }
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      // The save chains a real file write into a drift insert.
      // In the test environment that chain advances only while
      // the real event loop turns, so cycle real-time windows
      // with pumps until the review page pops, then settle. (On
      // device the same chain is ordinary async and completes
      // on its own — the shipped bottle-label save does file IO
      // then repository writes the same way.)
      for (var i = 0; i < 15; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();
        if (find.byType(DocumentReviewPage).evaluate().isEmpty) break;
      }
      await tester.pumpAndSettle();
    }

    testWidgets('nothing is saved until the user confirms, and '
        'the confirmed values are what save', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);
      // NOTE: no dart:io awaits in a widget-test body — real file
      // IO deadlocks the fake-async zone. Directory checks are
      // synchronous here, and store reads go through runAsync.
      final dir = Directory.systemTemp.createTempSync('zg-review');
      final store = DocumentStore(documentsDir: () async => dir);
      final bytes = Uint8List.fromList([7, 7, 7, 7]);
      final draft = ImportedPdfDraft(
        bytes: bytes,
        sourceName: 'ecg-dec.pdf',
        lines: geLines,
        ekg: parseEkgReport(geLines),
      );

      await openReview(
        tester,
        repository: repository,
        draft: draft,
        store: store,
      );

      // The review rule: a parsed draft sitting on the review
      // screen has written nothing — no record, no file.
      expect(await repository.documentRepository.documents(), isEmpty);
      expect(dir.listSync(), isEmpty);

      // The parsed values are prefilled for review…
      expect(
        tester.widget<TextField>(fieldByLabel('Heart rate (bpm)'))
            .controller
            ?.text,
        '72',
      );
      // …and the user corrects one before confirming.
      await tester.enterText(fieldByLabel('Heart rate (bpm)'), '75');

      await tapSave(tester);
      // The save popped back to the host.
      expect(find.text('Open review'), findsOneWidget);

      final docs = await repository.documentRepository.documents();
      expect(docs, hasLength(1));
      final doc = docs.single;
      expect(doc.kind, DocumentRecord.kindEkg);
      expect(doc.heartRateBpm, 75, reason: 'the confirmed value wins');
      expect(doc.prIntervalMs, 164);
      expect(doc.qtcIntervalMs, 428);
      expect(doc.axisDegrees, 45);
      expect(doc.rhythm, 'Normal sinus rhythm');
      expect(doc.documentDate, DateTime(2026, 12, 3));
      expect(doc.extractedText, contains('QTc: 428 ms'));
      expect(doc.byteSize, bytes.length);
      // The original bytes are stored under the record's name.
      expect(
        await tester.runAsync(() => store.bytesFor(doc.fileName)),
        bytes,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('a non-EKG report reviews as text and title only',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = LogRepository(db);
      addTearDown(db.close);
      final dir = Directory.systemTemp.createTempSync('zg-review2');
      final store = DocumentStore(documentsDir: () async => dir);
      final draft = ImportedPdfDraft(
        bytes: Uint8List.fromList([1, 2]),
        sourceName: 'labs.pdf',
        lines: const ['Complete Blood Count', 'WBC 5.4'],
        ekg: null,
      );

      await openReview(
        tester,
        repository: repository,
        draft: draft,
        store: store,
      );

      expect(find.text('Report'), findsOneWidget);
      expect(fieldByLabel('Heart rate (bpm)'), findsNothing);
      expect(find.textContaining('WBC 5.4'), findsOneWidget);

      await tapSave(tester);
      expect(find.text('Open review'), findsOneWidget);

      final docs = await repository.documentRepository.documents();
      expect(docs, hasLength(1));
      expect(docs.single.kind, DocumentRecord.kindReport);
      expect(docs.single.hasEkgFields, isFalse);
      expect(docs.single.extractedText, contains('WBC 5.4'));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });
}
