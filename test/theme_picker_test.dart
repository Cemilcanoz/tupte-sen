// Issue #12. ThemePicker: seçim AppTheme.mode'a ve kalıcı ayara yazılır.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/settings/theme_picker.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTheme.mode.value = ThemeMode.system;
  });

  testWidgets('Koyu seçilince tema değişir ve kaydedilir', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ThemePicker())));
    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    expect(AppTheme.mode.value, ThemeMode.dark);

    AppTheme.mode.value = ThemeMode.system;
    await AppTheme.load();
    expect(AppTheme.mode.value, ThemeMode.dark);
  });

  testWidgets('Açık seçilince light olur', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ThemePicker())));
    await tester.tap(find.text('Açık'));
    await tester.pumpAndSettle();
    expect(AppTheme.mode.value, ThemeMode.light);
  });
}
