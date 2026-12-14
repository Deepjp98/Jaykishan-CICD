import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:jaykishan_cicd/config/env_loader.dart';
import 'package:jaykishan_cicd/main.dart';

void main() {
  test('EnvLoader.parse skips comments and blanks', () {
    final map = EnvLoader.parse('# c\n\nA=1\nURL=https://x.com/a=b\n');
    expect(map, {'A': '1', 'URL': 'https://x.com/a=b'});
  });

  testWidgets('Home screen shows all environments', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('DEV'), findsOneWidget);
    expect(find.text('UAT'), findsOneWidget);
    expect(find.text('PROD'), findsOneWidget);
    expect(find.text('https://uat-api.example.com'), findsOneWidget);
  });
}
