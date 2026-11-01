import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/main.dart';

void main() {
  testWidgets('app shell shows the five main tabs', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repository = LogRepository(db);
    await tester.pumpWidget(ZebraGuardianApp(repository: repository));
    await tester.pumpAndSettle();
    expect(find.text('Zebra Guardian'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);
    await db.close();
  });
}
