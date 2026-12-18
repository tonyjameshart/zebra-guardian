import 'pantry_photo.dart';

/// Pure merge logic for v47 multi-barcode photo decoding.
/// Kept free of ML Kit / Flutter imports so it is unit-testable
/// anywhere (see test/barcode_merge_v47_test.dart).

/// Normalize a decoded barcode for pantry matching:
/// - strips spaces/hyphens ML Kit sometimes inserts;
/// - UPC-A (12 digits) and its zero-padded EAN-13 spelling
///   (13 digits, leading 0) normalize to the 12-digit UPC-A, so a
///   shelf photo and a receipt line for the same product merge;
/// - returns null for empty/non-retail values and for UPC/EAN
///   codes whose check digit fails (a mis-decode must never
///   become a pantry item or a lookup).
String? normalizeBarcodeValue(String raw) {
  final digits = raw.replaceAll(RegExp(r'[\s-]'), '').trim();
  if (digits.isEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(digits)) {
    // Code128/39 may carry letters; keep alphanumerics as-is,
    // bounded, for manual review. Never look these up as UPCs.
    if (RegExp(r'^[A-Za-z0-9]{4,32}$').hasMatch(digits)) return digits;
    return null;
  }
  var code = digits;
  if (code.length == 13 && code.startsWith('0')) code = code.substring(1);
  switch (code.length) {
    case 8: // EAN-8
    case 12: // UPC-A
    case 13: // EAN-13 (non-zero leading)
      return _validCheckDigit(code) ? code : null;
    default:
      return null;
  }
}

bool _validCheckDigit(String code) {
  final nums = code.split('').map(int.parse).toList();
  final check = nums.removeLast();
  var sum = 0;
  // Weight from the right: the digit left of the check digit
  // weighs 3 for UPC-A/EAN-13 and EAN-8 alike once lengths are
  // normalized as above.
  for (var i = 0; i < nums.length; i++) {
    final fromRight = nums.length - i;
    sum += nums[i] * (fromRight.isOdd ? 3 : 1);
  }
  return (10 - (sum % 10)) % 10 == check;
}

/// Normalize + de-duplicate, preserving first-seen order.
List<String> dedupeBarcodes(Iterable<String> rawValues) {
  final seen = <String>{};
  final out = <String>[];
  for (final raw in rawValues) {
    final code = normalizeBarcodeValue(raw);
    if (code != null && seen.add(code)) out.add(code);
  }
  return out;
}

/// Merge decoded barcodes into OCR/receipt review items:
/// - a code matching an item's UPC (either spelling) raises that
///   item's confidence to 0.98 — two independent reads agree;
/// - an unmatched code becomes its own review row named
///   "Barcode <code>" with needsCheck confidence, for the caller
///   to enrich via ProductLookupService (Open Food Facts) or the
///   user to rename/remove. Quantity is never inflated: the same
///   code in many frames/photos is still one row.
List<PantryCaptureItem> mergeBarcodesIntoItems(
  List<PantryCaptureItem> items,
  List<String> barcodes,
) {
  final codes = dedupeBarcodes(barcodes);
  final byUpc = <String, int>{};
  for (var i = 0; i < items.length; i++) {
    final upc = items[i].upc;
    if (upc != null) {
      // Match on raw digits (either spelling) even if the OCR'd
      // UPC fails its check digit — OCR misreads digits, the
      // decoded stripes are the authority and replace it below.
      var digits = upc.replaceAll(RegExp(r'[\s-]'), '');
      if (digits.length == 13 && digits.startsWith('0')) {
        digits = digits.substring(1);
      }
      if (digits.isNotEmpty) byUpc[digits] = i;
    }
  }
  final out = [...items];
  for (final code in codes) {
    final match = byUpc[code];
    if (match != null) {
      final item = out[match];
      out[match] = PantryCaptureItem(
        name: item.name,
        quantity: item.quantity,
        expiryDate: item.expiryDate,
        upc: code,
        allergenHints: item.allergenHints,
        glutenFreeClaim: item.glutenFreeClaim,
        glutenRisk: item.glutenRisk,
        confidence: 0.98,
      );
    } else {
      out.add(
        PantryCaptureItem(
          name: 'Barcode $code',
          upc: code,
          confidence: 0.5,
        ),
      );
    }
  }
  return out;
}
