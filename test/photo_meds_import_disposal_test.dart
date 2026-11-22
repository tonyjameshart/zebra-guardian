import 'dart:io';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/import/import_medications_photo_page.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// B1 regression test (2026-11-10 code review, finding F1): the
/// pharmacy-photo import page creates three TextEditingControllers
/// per parsed medication and, before this fix, never disposed any
/// of them. The flow below drives the real page end to end with
/// the platform pieces faked (file picker, temp directory, ML Kit
/// text recognition), then pops the page and proves every row
/// controller was disposed with it: writing to a disposed
/// controller throws in debug builds.

class _FakeFilePicker extends FilePicker {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    return FilePickerResult([
      PlatformFile(
        name: 'sheet.jpg',
        size: 3,
        bytes: Uint8List.fromList(const [1, 2, 3]),
      ),
    ]);
  }
}

/// The ML Kit result payload for [lines], in the shape
/// RecognizedText.fromJson parses: one block, one line per string.
Map<String, dynamic> _ocrPayload(List<String> lines) {
  Map<String, dynamic> rect() => <String, dynamic>{
        'left': 0,
        'top': 0,
        'right': 100,
        'bottom': 10,
      };
  List<Map<String, dynamic>> points() => [
        <String, dynamic>{'x': 0, 'y': 0},
      ];
  return <String, dynamic>{
    'text': lines.join('\n'),
    'blocks': [
      <String, dynamic>{
        'text': lines.join('\n'),
        'rect': rect(),
        'recognizedLanguages': ['en'],
        'points': points(),
        'lines': [
          for (final line in lines)
            <String, dynamic>{
              'text': line,
              'rect': rect(),
              'confidence': null,
              'angle': null,
              'recognizedLanguages': ['en'],
              'points': points(),
              'elements': <dynamic>[],
            },
        ],
      },
    ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ocrChannel = MethodChannel('google_mlkit_text_recognizer');
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');

  // The two-med pharmacy sheet from photo_import_parsers_test.
  const sheetLines = [
    'Corner Pharmacy',
    '401-555-0100',
    'Patient: J Doe',
    'Rx 1234567',
    'ATORVASTATIN 20 MG TABLET',
    'Take 1 tablet by mouth every evening',
    'Qty 90',
    'Refills: 3',
    'CETIRIZINE 10 MG TABLET',
    'Take 1 tablet by mouth once daily as needed for allergies',
    'Discard after 01/01/2027',
  ];

  setUp(() {
    FilePicker.platform = _FakeFilePicker();
    // In tests no platform plugin registers itself, so
    // path_provider answers on its method channel; point the
    // temp directory at the host's real one (the OCR helper
    // stages and deletes a real file there).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (call) async {
      if (call.method == 'getTemporaryDirectory') {
        return Directory.systemTemp.path;
      }
      return null;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ocrChannel, (call) async {
      if (call.method == 'vision#startTextRecognizer') {
        return _ocrPayload(sheetLines);
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ocrChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, null);
  });

  testWidgets('photo import flow disposes row controllers on pop',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LogRepository(db);

    await tester.pumpWidget(
      MaterialApp(
        home: AppStringsScope(
          language: AppLanguage.english,
          child: ImportMedicationsPhotoPage(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    // The OCR helper stages a real temp file, and real IO cannot
    // complete inside the widget test's fake-async zone: the pick
    // pipeline advances one real-async step per cycle, so
    // alternate real waits with pumps until the rows render.
    final fields = find.byType(TextField);
    for (var i = 0; i < 20 && fields.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Two medications parsed from the sheet: three text fields
    // per row (name, dose, times).
    expect(fields, findsNWidgets(6));
    final controllers = tester
        .widgetList<TextField>(fields)
        .map((field) => field.controller!)
        .toList();

    // Unmount inside the test (the import_entry_test pattern) so
    // the page's dispose runs here, not after the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));

    for (final controller in controllers) {
      expect(
        () => controller.text = 'changed after dispose',
        throwsA(isA<FlutterError>()),
        reason: 'row controllers are disposed with the page',
      );
    }
  });
}
