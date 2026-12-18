/// Parses receipt lines into structured ReceiptLine objects using heuristic rules.
/// Skips summary lines, requires decimal prices, and cleans names conservatively.
List<ReceiptLine> parseReceiptLines(List<String> lines) {
  final results = <ReceiptLine>[];
  final summaryPattern = RegExp(
    r'^(subtotal|total|tax|change|cash|visa|mastercard|amex|discover|debit|credit|balance due|amount due|tendered|you saved|savings|rewards|points)\b[^a-z]*\$?\d+\.\d{2}\s*[a-z]?$',
    caseSensitive: false,
  );
  final pricePattern = RegExp(r'\s*\$?(\d+[.,]\d{2})\s*([A-Za-z])?$');

  final paymentPattern = RegExp(
    r'(visa|mastercard|amex|discover|debit|credit|appr|ref\s*#|trans\s*id|validation|tc#|change due|tend\b|total purchase|payment service)',
    caseSensitive: false,
  );
  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (paymentPattern.hasMatch(line)) continue;
    // Weighed continuation, e.g. "2.59 lb. @ 1.00 lb. / 0.68 1.76"
    // under ORG BANANAS: attach weight + price to previous item.
    final weighed = RegExp(
      r'^(\d+(?:\.\d+)?)\s*lb\.?\s*@.*?(\d+\.\d{2})$',
    ).firstMatch(line);
    if (weighed != null && results.isNotEmpty) {
      final prev = results.removeLast();
      results.add(
        ReceiptLine(
          name: prev.name,
          quantity: double.parse(weighed.group(1)!),
          price: double.parse(weighed.group(2)!),
          isFood: prev.isFood,
          raw: prev.raw,
          upc: prev.upc,
          allergenHints: prev.allergenHints,
        ),
      );
      continue;
    }
    if (RegExp(
      r'^\d+(?:\.\d+)?\s*(lb|l|oz)\b',
      caseSensitive: false,
    ).hasMatch(line)) {
      continue;
    }
    if (line.length < 3 || !RegExp(r'[a-zA-Z]').hasMatch(line)) continue;

    if (summaryPattern.hasMatch(line)) continue;

    final priceMatch = pricePattern.firstMatch(line);
    if (priceMatch == null) {
      // Priceless UPC line (weighed produce): pending item, the
      // weighed continuation line supplies qty + price.
      final upcOnly = RegExp(
        r'^(.+?)\s+(\d{11,14})\s*[A-Za-z]?$',
      ).firstMatch(line);
      if (upcOnly != null) {
        final nm = upcOnly.group(1)!.trim();
        results.add(
          ReceiptLine(
            name: nm,
            quantity: 1,
            price: null,
            isFood: true,
            raw: line,
            upc: upcOnly.group(2),
            allergenHints: allergenHintsFor(nm),
          ),
        );
      }
      continue;
    }

    final priceStr = priceMatch.group(1)!;
    final price = double.parse(priceStr.replaceAll(',', '.'));
    final workingString = line.substring(0, priceMatch.start);

    String name = '';
    double quantity = 1.0;

    // Step 4a: Weighed
    var m = RegExp(
      r'^(.*?)\s*(\d+(?:\.\d+)?)\s*lb\s*@\s*(\d+(?:\.\d+)?)(?:\s*/\s*lb)?\s*$',
    ).firstMatch(workingString);
    if (m != null) {
      name = m.group(1)!;
      quantity = double.parse(m.group(2)!);
    } else {
      // Step 4b: Count @ unit price
      m = RegExp(
        r'^(.*?)\s*(\d+(?:\.\d+)?)\s*@\s*(\d+(?:\.\d+)?)\s*$',
      ).firstMatch(workingString);
      if (m != null) {
        name = m.group(1)!;
        quantity = double.parse(m.group(2)!);
      } else {
        // Step 4c: Leading count
        m = RegExp(
          r'^(\d+(?:\.\d+)?)\s*[xX]\s+(.+)$',
        ).firstMatch(workingString);
        if (m != null) {
          quantity = double.parse(m.group(1)!);
          name = m.group(2)!;
        } else {
          // Step 4d: Trailing count
          m = RegExp(
            r'^(.+?)\s*[xX]\s*(\d+(?:\.\d+)?)$',
          ).firstMatch(workingString);
          if (m != null) {
            name = m.group(1)!;
            quantity = double.parse(m.group(2)!);
          } else {
            // Step 4e: Default
            name = workingString;
          }
        }
      }
    }

    // Step 5: Name cleanup. Whitespace and a leading SKU run
    // only: a trailing tax flag was already consumed as part
    // of the price match, and stripping trailing letters here
    // could eat a real one-letter word (VITAMIN D).
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (RegExp(r'^\d{4,}\s+[a-zA-Z]').hasMatch(name)) {
      name = name.replaceFirst(RegExp(r'^\d{4,}\s+'), '');
    }
    // UPC/EAN: 11-14 digit run in the name column (Walmart-style
    // "GV KDNY BEAN 078742370850 F 0.92").
    String? upc;
    final upcMatch = RegExp(r'\b(\d{11,14})\b').firstMatch(name);
    if (upcMatch != null) {
      upc = upcMatch.group(1);
      name = name.replaceFirst(upcMatch.group(0)!, '').trim();
      name = name.replaceAll(RegExp(r'\s+'), ' ');
      // Trailing tax flag letter left after UPC removal.
      name = name.replaceFirst(RegExp(r'\s+[A-Za-z]$'), '');
    }
    if (name.isEmpty) continue;

    // Step 6: isFood
    final lowerName = name.toLowerCase();
    final nonFoodKeywords = [
      'batter',
      'detergent',
      'laundry',
      'dish soap',
      'hand soap',
      'soap',
      'shampoo',
      'conditioner',
      'toothpaste',
      'toothbrush',
      'deodorant',
      'paper towel',
      'toilet paper',
      'tissue',
      'trash bag',
      'garbage bag',
      'gift card',
      'cleaner',
      'bleach',
      'sponge',
      'foil',
      'plastic wrap',
      'light bulb',
      'lotion',
      'sunscreen',
    ];
    bool isFood = true;
    for (final kw in nonFoodKeywords) {
      if (lowerName.contains(kw)) {
        isFood = false;
        break;
      }
    }

    results.add(
      ReceiptLine(
        name: name,
        quantity: quantity,
        price: price,
        isFood: isFood,
        raw: line,
        upc: upc,
        allergenHints: allergenHintsFor(name),
      ),
    );
  }
  // Merge duplicates (same UPC, else same name): quantities and
  // prices add up, so three kidney-bean lines become qty 3.
  final merged = <String, ReceiptLine>{};
  for (final r in results) {
    final key = r.upc ?? r.name.toLowerCase();
    final prev = merged[key];
    merged[key] = prev == null
        ? r
        : ReceiptLine(
            name: prev.name,
            quantity: prev.quantity + r.quantity,
            price: (prev.price ?? 0) + (r.price ?? 0),
            isFood: prev.isFood,
            raw: prev.raw,
            upc: prev.upc,
            allergenHints: prev.allergenHints,
          );
  }
  return merged.values.toList();
}

class ReceiptLine {
  final String name;
  final double quantity;
  final double? price;
  final bool isFood;
  final String raw;
  final String? upc;
  final List<String> allergenHints;
  bool get routesToPantry => isFood;

  const ReceiptLine({
    required this.name,
    required this.quantity,
    this.price,
    required this.isFood,
    required this.raw,
    this.upc,
    this.allergenHints = const [],
  });
}

class ReceiptSummary {
  const ReceiptSummary({this.subtotal, this.tax, this.total});
  final double? subtotal;
  final double? tax;
  final double? total;
}

/// Subtotal/tax/total only. Payment lines (card, approval, ref,
/// transaction, validation, TC#) are never parsed or stored.
ReceiptSummary parseReceiptSummary(List<String> lines) {
  double? subtotal, tax, total;
  for (final raw in lines) {
    final line = raw.trim();
    final m = RegExp(
      r'^(subtotal|tax|total)\s+\$?(\d+\.\d{2})$',
      caseSensitive: false,
    ).firstMatch(line);
    if (m == null) continue;
    final v = double.parse(m.group(2)!);
    switch (m.group(1)!.toLowerCase()) {
      case 'subtotal':
        subtotal = v;
      case 'tax':
        tax = v;
      case 'total':
        total = v;
    }
  }
  return ReceiptSummary(subtotal: subtotal, tax: tax, total: total);
}

const _allergenWords = {
  'egg': 'egg',
  'eggs': 'egg',
  'sesame': 'sesame',
  'nut': 'tree nut',
  'nuts': 'tree nut',
  'peanut': 'peanut',
  'milk': 'milk',
  'cheese': 'milk',
  'wheat': 'wheat/gluten',
  'soy': 'soy',
  'shrimp': 'shellfish',
  'fish': 'fish',
};

List<String> allergenHintsFor(String name) {
  final lower = ' ${name.toLowerCase()} ';
  final out = <String>{};
  _allergenWords.forEach((word, label) {
    if (lower.contains(' $word ') || lower.contains(' $word')) {
      out.add(label);
    }
  });
  return out.toList()..sort();
}
