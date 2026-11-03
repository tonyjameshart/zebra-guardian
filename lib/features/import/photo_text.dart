import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

/// On-device text recognition for document photos (pharmacy sheets,
/// product packaging, cookbook pages). Uses ML Kit's bundled Latin
/// model: the photo and its text never leave the phone. Returns the
/// recognized text as trimmed lines in reading order; the parsers
/// downstream decide what the lines mean.
///
/// The recognizer works on files, so the picked image bytes are
/// staged in the temp directory and deleted again right after.
Future<List<String>> recognizePhotoLines(
  Uint8List bytes, {
  String extension = 'jpg',
}) async {
  final dir = await getTemporaryDirectory();
  final file = File(
    '${dir.path}/zg-ocr-${DateTime.now().millisecondsSinceEpoch}.$extension',
  );
  await file.writeAsBytes(bytes);
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result = await recognizer.processImage(
      InputImage.fromFilePath(file.path),
    );
    final lines = <String>[];
    for (final block in result.blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isNotEmpty) lines.add(text);
      }
    }
    return lines;
  } finally {
    await recognizer.close();
    try {
      await file.delete();
    } catch (_) {
      // A leftover temp photo is a cache problem, not a user error.
    }
  }
}
