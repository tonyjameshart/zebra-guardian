import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:path_provider/path_provider.dart';

import 'barcode_merge.dart';

/// True multi-barcode still-photo decoding (v47).
///
/// ML Kit Barcode Scanning runs on-device on Android and iOS and
/// returns EVERY barcode it can decode in one image — shelf,
/// spice-rack, receipt, or a video frame — not just the first.
/// The photo never leaves the phone; only a later user-visible
/// Open Food Facts lookup sends the barcode digits (existing
/// privacy-ledger path in ProductLookupService).
///
/// Formats are restricted to retail product codes so shelf-edge
/// QR codes / Wi-Fi codes never become pantry items.
const _retailFormats = [
  BarcodeFormat.upca,
  BarcodeFormat.upce,
  BarcodeFormat.ean13,
  BarcodeFormat.ean8,
  BarcodeFormat.code128,
  BarcodeFormat.code39,
  BarcodeFormat.itf,
];

/// Decode all retail barcodes in one image. Returns normalized,
/// check-digit-validated, de-duplicated codes (see
/// [normalizeBarcodeValue]); invalid decodes are dropped rather
/// than guessed at.
Future<List<String>> decodeBarcodesInPhoto(
  Uint8List bytes, {
  String extension = 'jpg',
}) async {
  final dir = await getTemporaryDirectory();
  final file = File(
    '${dir.path}/zg-barcode-${DateTime.now().millisecondsSinceEpoch}.$extension',
  );
  await file.writeAsBytes(bytes);
  final scanner = BarcodeScanner(formats: _retailFormats);
  try {
    final barcodes = await scanner.processImage(
      InputImage.fromFilePath(file.path),
    );
    return dedupeBarcodes([
      for (final b in barcodes) b.rawValue ?? b.displayValue ?? '',
    ]);
  } finally {
    await scanner.close();
    try {
      await file.delete();
    } catch (_) {
      // Leftover temp photo is a cache problem, not a user error.
    }
  }
}

/// Decode barcodes across several images / video frames and merge.
/// The same physical product seen in three frames is ONE code:
/// quantity is the user's call on the review screen, never
/// inflated by frame count.
Future<List<String>> decodeBarcodesInPhotos(
  List<(Uint8List, String)> images,
) async {
  final all = <String>[];
  for (final (bytes, ext) in images) {
    all.addAll(await decodeBarcodesInPhoto(bytes, extension: ext));
  }
  return dedupeBarcodes(all);
}
