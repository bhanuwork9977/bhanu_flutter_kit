import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses Material 3 and light brightness', () {
      final theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, equals(Brightness.light));
      expect(theme.scaffoldBackgroundColor, equals(AppColors.lightBackground));
    });

    test('dark theme uses Material 3 and dark brightness', () {
      final theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, equals(Brightness.dark));
      expect(theme.scaffoldBackgroundColor, equals(AppColors.darkBackground));
    });

    test('supports custom primary color override', () {
      const customColor = Color(0xFF7C3AED);
      final theme = AppTheme.light(primaryColor: customColor);
      expect(theme.colorScheme.primary, equals(customColor));
    });
  });
}
