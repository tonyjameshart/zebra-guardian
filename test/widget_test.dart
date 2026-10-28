import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/main.dart';

void main() {
  testWidgets('app shell shows the four main tabs', (tester) async {
    final repository = LogRepository(AppDatabase(NativeDatabase.memory()));
    await tester.pumpWidget(ZebraGuardianApp(repository: repository));
    expect(find.text('Zebra Guardian'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);
  });
}
