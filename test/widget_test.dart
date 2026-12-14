import 'package:flutter_test/flutter_test.dart';

import 'package:jaykishan_cicd/main.dart';

void main() {
  testWidgets('Home screen shows the current environment config', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Default flavor when no --dart-define is passed is dev.
    expect(find.text('DEV'), findsOneWidget);
    expect(find.text('FLAVOR'), findsOneWidget);
    expect(find.text('BASE_URL'), findsOneWidget);
    expect(find.text('ENABLE_LOGGING'), findsOneWidget);
  });
}
