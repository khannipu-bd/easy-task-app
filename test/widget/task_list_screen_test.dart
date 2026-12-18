import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_task/presentation/screens/task_list_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return null;
        });
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TaskListScreen Widget Tests', () {
    testWidgets('should render app header, filter chips, and empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: TaskListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('EasyTask 🚀'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('Shopping'), findsOneWidget);
      expect(find.text('No pending tasks found!'), findsOneWidget);
    });

    testWidgets('should switch to Completed tab when tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: TaskListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap on Completed navigation destination
      final completedTab = find.text('Completed');
      expect(completedTab, findsOneWidget);

      await tester.tap(completedTab);
      await tester.pumpAndSettle();

      expect(find.text('Completed ✅'), findsOneWidget);
      expect(find.text('No completed tasks yet!'), findsOneWidget);
    });
  });
}
