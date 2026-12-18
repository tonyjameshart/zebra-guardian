import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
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

/// Long receipts/shelf photos: ML Kit on the whole tall image
/// downscales text until lines garble (Tony receipt: only 2 items).
/// Slice into overlapping vertical tiles, upscale + contrast each,
/// OCR per tile, merge lines dropping tile-overlap duplicates.
Future<List<String>> recognizePhotoLinesTiled(
  Uint8List bytes, {
  String extension = 'jpg',
}) async {
  final decoded = img.decodeImage(bytes);
  if (decoded == null || decoded.height < decoded.width * 1.6) {
    return recognizePhotoLines(bytes, extension: extension);
  }
  final tiles = <Uint8List>[];
  const tileCount = 5;
  final tileH = (decoded.height / tileCount).ceil();
  final overlap = (tileH * 0.18).ceil();
  for (var i = 0; i < tileCount; i++) {
    final y = (i * tileH - overlap).clamp(0, decoded.height - 1);
    final h = (tileH + overlap * 2).clamp(1, decoded.height - y);
    var tile = img.copyCrop(
      decoded,
      x: 0,
      y: y,
      width: decoded.width,
      height: h,
    );
    if (tile.width < 1600) {
      tile = img.copyResize(tile, width: 1600);
    }
    tile = img.grayscale(tile);
    tile = img.adjustColor(tile, contrast: 1.25);
    tiles.add(Uint8List.fromList(img.encodeJpg(tile, quality: 92)));
  }
  final merged = <String>[];
  final seenTail = <String>{};
  for (final tile in tiles) {
    final lines = await recognizePhotoLines(tile, extension: 'jpg');
    for (final line in lines) {
      final key = line.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      // Drop overlap duplicates only near tile boundaries: keep a
      // line if it is not among the last 8 merged lines.
      final tail = merged.length > 8
          ? merged.sublist(merged.length - 8)
          : merged;
      if (tail.any(
        (l) => l.toLowerCase().replaceAll(RegExp(r'\s+'), ' ') == key,
      )) {
        continue;
      }
      seenTail.add(key);
      merged.add(line);
    }
  }
  return merged;
}
