import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/main.dart';

void main() {
  testWidgets('app shell shows the four main tabs', (tester) async {
    await tester.pumpWidget(const ZebraGuardianApp());
    expect(find.text('Zebra Guardian'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);
  });
}
