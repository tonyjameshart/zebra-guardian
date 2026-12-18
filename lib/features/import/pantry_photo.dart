/// Guesses a pantry entry from the text lines recognized on a
/// product packaging photo. Packaging is the least structured
/// document the importer reads, so this is deliberately a guess for
/// the review screen to correct: a likely product name (the first
/// line that is not label furniture), a use-by date when one is
/// printed, and the full line list so the user can tap the line
/// that is actually the name.
library;

class PantryGuess {
  const PantryGuess({this.name, this.expiryDate, required this.lines});

  final String? name;
  final DateTime? expiryDate;
  final List<String> lines;
}

final _noisePrefixes = [
  'nutrition facts',
  'serving size',
  'servings per',
  'calories',
  '% daily value',
  'ingredients',
  'contains',
  'distributed by',
  'manufactured',
  'net wt',
  'net weight',
  'best by',
  'use by',
  'sell by',
  'exp ',
  'gluten-free',
  'gluten free',
  'certified',
  'keep refrigerated',
  'refrigerate after',
  'directions',
  'warning',
];

bool _isNoise(String line) {
  final lower = line.toLowerCase();
  for (final prefix in _noisePrefixes) {
    if (lower.startsWith(prefix)) return true;
  }
  // Barcode digit runs and prices are not names.
  if (RegExp(r'^[\d\s.\$]+$').hasMatch(line)) return true;
  // ALL-CAPS legal small print rarely names the product.
  if (line.length > 40 && line == line.toUpperCase()) return true;
  return false;
}

bool _looksLikeName(String line) {
  if (line.length < 3) return false;
  final letters = line.replaceAll(RegExp(r'[^A-Za-z]'), '').length;
  return letters >= 3;
}

final _fullDate = RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})');
final _monthYear = RegExp(
  r'(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?\s+(\d{4})',
  caseSensitive: false,
);

DateTime? _dateFromMatch(int month, int day, int year) {
  final y = year < 100 ? 2000 + year : year;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  return DateTime(y, month, day);
}

DateTime? _findExpiry(List<String> lines) {
  for (final line in lines) {
    final lower = line.toLowerCase();
    final labeled =
        lower.contains('best by') ||
        lower.contains('use by') ||
        lower.contains('sell by') ||
        lower.contains('exp');
    final full = _fullDate.firstMatch(line);
    if (full != null && labeled) {
      final date = _dateFromMatch(
        int.parse(full.group(1)!),
        int.parse(full.group(2)!),
        int.parse(full.group(3)!),
      );
      if (date != null) return date;
    }
    if (labeled) {
      final my = _monthYear.firstMatch(line);
      if (my != null) {
        const months = {
          'jan': 1,
          'feb': 2,
          'mar': 3,
          'apr': 4,
          'may': 5,
          'jun': 6,
          'jul': 7,
          'aug': 8,
          'sep': 9,
          'oct': 10,
          'nov': 11,
          'dec': 12,
        };
        final month = months[my.group(1)!.toLowerCase().substring(0, 3)];
        final year = int.parse(my.group(2)!);
        if (month != null) {
          // Month-only dates mean "good through that month".
          return DateTime(year, month + 1, 0);
        }
      }
    }
  }
  // Unlabeled fallback: a lone full date on the package is usually
  // the use-by date.
  for (final line in lines) {
    final full = _fullDate.firstMatch(line);
    if (full != null) {
      final date = _dateFromMatch(
        int.parse(full.group(1)!),
        int.parse(full.group(2)!),
        int.parse(full.group(3)!),
      );
      if (date != null) return date;
    }
  }
  return null;
}

/// Builds the guess the review screen starts from.
PantryGuess guessPantryFromLines(List<String> lines) {
  String? name;
  for (final line in lines) {
    if (_isNoise(line)) continue;
    if (_looksLikeName(line)) {
      name = line;
      break;
    }
  }
  return PantryGuess(name: name, expiryDate: _findExpiry(lines), lines: lines);
}

/// One item from a shelf/label/receipt capture review.
class PantryCaptureItem {
  const PantryCaptureItem({
    required this.name,
    this.quantity = 1,
    this.expiryDate,
    this.upc,
    this.allergenHints = const [],
    this.glutenFreeClaim = false,
    this.glutenRisk = false,
    this.confidence = 0.5,
  });
  final String name;
  final double quantity;
  final DateTime? expiryDate;
  final String? upc;
  final List<String> allergenHints;
  final bool glutenFreeClaim;
  final bool glutenRisk;

  /// 0..1 heuristic: UPC/known words raise it, short/occluded
  /// label fragments lower it. Low = user must check.
  final double confidence;
  bool get needsCheck => confidence < 0.6;
}

const _captureAllergens = {
  'wheat': 'wheat/gluten',
  'barley': 'barley/gluten',
  'rye': 'rye/gluten',
  'malt': 'malt/gluten',
  'milk': 'milk',
  'egg': 'egg',
  'eggs': 'egg',
  'peanut': 'peanut',
  'soy': 'soy',
  'sesame': 'sesame',
  'almond': 'tree nut',
  'walnut': 'tree nut',
  'shrimp': 'shellfish',
  'fish': 'fish',
};

/// Extract many pantry items from OCR lines of a shelf, labels, or
/// several photos/video frames merged. Duplicates merge quantity.
/// Allergen/gluten flags come from label words only — a hint for
/// review, never a safety verdict.
List<PantryCaptureItem> extractPantryItems(List<String> lines) {
  final allText = lines.join(' ').toLowerCase();
  final glutenFree =
      allText.contains('gluten-free') ||
      allText.contains('gluten free') ||
      allText.contains('sin gluten');
  final expiry = _findExpiry(lines);
  final byKey = <String, PantryCaptureItem>{};
  for (final raw in lines) {
    var line = raw.trim();
    if (!_looksLikeName(line)) continue;
    if (_isNoise(line) && !line.toLowerCase().contains('gluten')) {
      continue;
    }
    if (line.toLowerCase().startsWith('contains')) continue;
    String? upc;
    final upcMatch = RegExp(r'\b(\d{11,14})\b').firstMatch(line);
    if (upcMatch != null) {
      upc = upcMatch.group(1);
      line = line.replaceFirst(upcMatch.group(0)!, '').trim();
    }
    var qty = 1.0;
    final qtyMatch = RegExp(
      r'\b(?:x|×)\s*(\d+)\b|\b(\d+)\s*(?:pack|ct|count)\b',
      caseSensitive: false,
    ).firstMatch(line);
    if (qtyMatch != null) {
      qty = double.parse(qtyMatch.group(1) ?? qtyMatch.group(2)!);
    }
    final name = line.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (name.length < 3) continue;
    final lower = name.toLowerCase();
    final hints = <String>{};
    _captureAllergens.forEach((word, label) {
      if (lower.contains(word)) hints.add(label);
    });
    final key = upc ?? lower;
    final prev = byKey[key];
    byKey[key] = PantryCaptureItem(
      name: prev?.name ?? name,
      quantity: (prev?.quantity ?? 0) + qty,
      expiryDate: expiry,
      upc: upc ?? prev?.upc,
      allergenHints: {...?prev?.allergenHints, ...hints}.toList()..sort(),
      glutenFreeClaim: glutenFree,
      glutenRisk: hints.any((h) => h.contains('gluten')),
      confidence: _confidenceFor(name, upc),
    );
  }
  return byKey.values.toList();
}

double _confidenceFor(String name, String? upc) {
  var score = 0.45;
  if (upc != null) score += 0.35;
  if (name.split(' ').length >= 2) score += 0.15;
  if (name.length >= 8) score += 0.1;
  if (RegExp(r'[^A-Za-z0-9 &\-]').hasMatch(name)) score -= 0.15;
  if (name.length < 5) score -= 0.2;
  return score.clamp(0.05, 0.98);
}
