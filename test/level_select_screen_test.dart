// LevelSelectScreen widget testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/game/game_screen.dart';
import 'package:tupte_sen/levels/level_select_screen.dart';
import 'package:tupte_sen/photos/settings_screen.dart';

void main() {
  Widget buildTestApp({ThemeMode themeMode = ThemeMode.light}) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const LevelSelectScreen(),
    );
  }

  testWidgets('açılışta başlık, foto kartı ve seviye 1 görünür',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Tüpte Sen'), findsOneWidget);
    expect(find.text('📸 Kendi fotoğraflarınla oyna'), findsOneWidget);
    expect(find.text('Toplar senin fotoğrafların olsun'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // Dokunma alanı en az 48x48 dp olmalı.
    final tileSize = tester.getSize(find.byKey(const ValueKey('level-1')));
    expect(tileSize.width, greaterThanOrEqualTo(48));
    expect(tileSize.height, greaterThanOrEqualTo(48));
  });

  testWidgets('kilitli seviyeye dokunmak sayfa açmaz', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    final lockedTile = find.byKey(const ValueKey('level-2'));
    expect(lockedTile, findsOneWidget);
    expect(find.text('2'), findsNothing);

    await tester.tap(lockedTile);
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(LevelSelectScreen), findsOneWidget);
  });

  testWidgets('foto kartı ve ayarlar ikonu SettingsScreen açar',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    await tester.tap(find.text('📸 Kendi fotoğraflarınla oyna'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('açık seviyeye dokununca GameScreen açılır', (tester) async {
    SharedPreferences.setMockInitialValues({'highest_unlocked': 3});
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('level-2')));
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('Seviye 2'), findsOneWidget);
  });

  testWidgets('#40: çözülünce kilit açılır, Sonraki seviye bir sonrakini açar', (tester) async {
    SharedPreferences.setMockInitialValues({'highest_unlocked': 1});
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('level-1')));
    await tester.pumpAndSettle();
    expect(find.text('Seviye 1'), findsOneWidget);

    // Kazanmayı taklit et: GameScreen'in sözleşmesi onSolved + pop(true).
    final game = tester.widget<GameScreen>(find.byType(GameScreen));
    game.onSolved!();
    Navigator.of(tester.element(find.byType(GameScreen))).pop(true);
    await tester.pumpAndSettle();

    expect(find.text('Seviye 2'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('highest_unlocked'), 2);
    expect(find.text('2'), findsOneWidget);
  });
}
