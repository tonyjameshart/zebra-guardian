import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/import_receipt_page.dart';
import 'package:zebra_guardian/features/import/receipt_text.dart';

/// Receipt review (Tony, 2026-11-20): nothing parsed is saved
/// silently. The review view must not call its confirm callback
/// until the user taps the confirm button, and then it must hand
/// over only the included lines (food by default; the non-food
/// line starts unticked).
void main() {
  const lines = [
    ReceiptLine(
      name: 'GF PASTA PENNE',
      quantity: 1,
      price: 3.49,
      isFood: true,
      raw: 'GF PASTA PENNE 3.49',
    ),
    ReceiptLine(
      name: 'AA BATTERIES 4PK',
      quantity: 1,
      price: 6.99,
      isFood: false,
      raw: 'AA BATTERIES 4PK 6.99',
    ),
  ];

  testWidgets('unconfirmed items are not saved; confirm sends only '
      'the included lines', (tester) async {
    List<ReceiptLine>? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReceiptReviewView(
            lines: lines,
            onConfirm: (result) async {
              confirmed = result;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pumping and settling saved nothing.
    expect(confirmed, isNull);

    // The food line starts ticked, the non-food line unticked.
    final boxes = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .toList();
    expect(boxes, hasLength(2));
    expect(boxes[0].value, isTrue);
    expect(boxes[1].value, isFalse);

    await tester.tap(find.widgetWithText(FilledButton, 'Add to pantry'));
    await tester.pumpAndSettle();

    expect(confirmed, isNotNull);
    expect(confirmed!.map((l) => l.name), ['GF PASTA PENNE']);
    expect(confirmed!.single.quantity, 1);
    expect(confirmed!.single.price, 3.49);
  });
}
