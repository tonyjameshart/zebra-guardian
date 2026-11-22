/// Parses receipt lines into structured ReceiptLine objects using heuristic rules.
/// Skips summary lines, requires decimal prices, and cleans names conservatively.
List<ReceiptLine> parseReceiptLines(List<String> lines) {
  final results = <ReceiptLine>[];
  final summaryPattern = RegExp(
    r'^(subtotal|total|tax|change|cash|visa|mastercard|amex|discover|debit|credit|balance due|amount due|tendered|you saved|savings|rewards|points)\b[^a-z]*\$?\d+\.\d{2}\s*[a-z]?$',
    caseSensitive: false,
  );
  final pricePattern = RegExp(r'\s*\$?(\d+\.\d{2})\s*([A-Za-z])?$');

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.length < 3 || !RegExp(r'[a-zA-Z]').hasMatch(line)) continue;

    if (summaryPattern.hasMatch(line)) continue;

    final priceMatch = pricePattern.firstMatch(line);
    if (priceMatch == null) continue;

    final priceStr = priceMatch.group(1)!;
    final price = double.parse(priceStr);
    final workingString = line.substring(0, priceMatch.start);

    String name = '';
    double quantity = 1.0;

    // Step 4a: Weighed
    var m = RegExp(r'^(.*?)\s*(\d+(?:\.\d+)?)\s*lb\s*@\s*(\d+(?:\.\d+)?)(?:\s*/\s*lb)?\s*$').firstMatch(workingString);
    if (m != null) {
      name = m.group(1)!;
      quantity = double.parse(m.group(2)!);
    } else {
      // Step 4b: Count @ unit price
      m = RegExp(r'^(.*?)\s*(\d+(?:\.\d+)?)\s*@\s*(\d+(?:\.\d+)?)\s*$').firstMatch(workingString);
      if (m != null) {
        name = m.group(1)!;
        quantity = double.parse(m.group(2)!);
      } else {
        // Step 4c: Leading count
        m = RegExp(r'^(\d+(?:\.\d+)?)\s*[xX]\s+(.+)$').firstMatch(workingString);
        if (m != null) {
          quantity = double.parse(m.group(1)!);
          name = m.group(2)!;
        } else {
          // Step 4d: Trailing count
          m = RegExp(r'^(.+?)\s*[xX]\s*(\d+(?:\.\d+)?)$').firstMatch(workingString);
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
    if (name.isEmpty) continue;

    // Step 6: isFood
    final lowerName = name.toLowerCase();
    final nonFoodKeywords = [
      'batter', 'detergent', 'laundry', 'dish soap', 'hand soap', 'soap',
      'shampoo', 'conditioner', 'toothpaste', 'toothbrush', 'deodorant',
      'paper towel', 'toilet paper', 'tissue', 'trash bag', 'garbage bag',
      'gift card', 'cleaner', 'bleach', 'sponge', 'foil', 'plastic wrap',
      'light bulb', 'lotion', 'sunscreen'
    ];
    bool isFood = true;
    for (final kw in nonFoodKeywords) {
      if (lowerName.contains(kw)) {
        isFood = false;
        break;
      }
    }

    results.add(ReceiptLine(name: name, quantity: quantity, price: price, isFood: isFood, raw: line));
  }
  return results;
}

class ReceiptLine {
  final String name;
  final double quantity;
  final double? price;
  final bool isFood;
  final String raw;
  bool get routesToPantry => isFood;

  const ReceiptLine({required this.name, required this.quantity, this.price, required this.isFood, required this.raw});
}