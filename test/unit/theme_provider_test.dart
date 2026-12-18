import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_task/providers/theme_provider.dart';

void main() {
  group('ThemeNotifier Unit Tests', () {
    test('themeProvider should default to Dark Mode (true)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final isDark = container.read(themeProvider);
      expect(isDark, true);
    });

    test('toggleTheme should toggle theme state between dark and light', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Initial state is true (Dark Mode)
      expect(container.read(themeProvider), true);

      // Toggle to Light Mode
      container.read(themeProvider.notifier).toggleTheme();
      expect(container.read(themeProvider), false);

      // Toggle back to Dark Mode
      container.read(themeProvider.notifier).toggleTheme();
      expect(container.read(themeProvider), true);
    });
  });
}
