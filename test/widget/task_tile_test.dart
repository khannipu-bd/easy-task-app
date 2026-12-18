import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_task/data/models/task_model.dart';
import 'package:easy_task/presentation/widgets/task_tile.dart';

void main() {
  final sampleTask = TaskModel(
    id: 'tile-1',
    title: 'Review PRs',
    description: 'Check pull requests for release',
    dueDate: DateTime(2025, 6, 15, 14, 30),
    category: 'Work',
  );

  group('TaskTile Widget Tests', () {
    testWidgets('should render task title, description, and category chip', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(
              task: sampleTask,
              onToggle: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Review PRs'), findsOneWidget);
      expect(find.text('Check pull requests for release'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
    });

    testWidgets('should trigger onToggle callback when icon button is pressed', (
      WidgetTester tester,
    ) async {
      bool toggleCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(
              task: sampleTask,
              onToggle: () => toggleCalled = true,
              onDelete: () {},
            ),
          ),
        ),
      );

      final iconButton = find.byType(IconButton);
      expect(iconButton, findsOneWidget);

      await tester.tap(iconButton);
      await tester.pump();

      expect(toggleCalled, true);
    });
  });
}
