import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/game/game_screen.dart';
import 'package:tupte_sen/game/stuck_banner.dart';
import 'package:tupte_sen/game/win_overlay.dart';
import 'package:tupte_sen/l10n/l10n.dart';
import 'package:tupte_sen/levels/level_select_screen.dart';
import 'package:tupte_sen/onboarding/onboarding_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget wrap(Widget child, {required Locale locale, ThemeMode mode = ThemeMode.light}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: child,
    );
  }

  testWidgets('OnboardingScreen TR ve EN dilinde doğru metinleri gösterir',
      (tester) async {
    await tester.pumpWidget(
      wrap(const OnboardingScreen(), locale: const Locale('tr')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Atla'), findsOneWidget);
    expect(find.text('Dokun, seç'), findsOneWidget);
    expect(find.text('İleri'), findsOneWidget);

    await tester.pumpWidget(
      wrap(const OnboardingScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Tap to pick'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('LevelSelectScreen ve SettingsScreen EN dilinde çevrilir',
      (tester) async {
    await tester.pumpWidget(
      wrap(const LevelSelectScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('📸 Play with your own photos'), findsOneWidget);
    expect(find.text('Use your own photos as balls'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Haptics'), findsOneWidget);
    expect(find.text('Privacy & about'), findsOneWidget);

    await tester.tap(find.text('Privacy & about'));
    await tester.pumpAndSettle();
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('Copy link'), findsOneWidget);
    expect(find.text('Open-source licenses'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('GameScreen, StuckBanner ve WinOverlay EN dilinde koyu temada çalışır',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const GameScreen(
          level: Level(
            number: 5,
            tubes: [
              [1, 2, 0, 2],
              [1, 2, 1, 0],
              [1, 0, 0],
            ],
          ),
        ),
        locale: const Locale('en'),
        mode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Level 5'), findsOneWidget);
    expect(find.byTooltip('Undo'), findsOneWidget);
    expect(find.byTooltip('Restart'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        Scaffold(
          bottomNavigationBar: StuckBanner(
            visible: true,
            onUndo: () {},
            onRestart: () {},
          ),
          body: WinOverlay(
            stars: 3,
            moves: 6,
            onNext: () {},
            onReplay: () {},
          ),
        ),
        locale: const Locale('en'),
        mode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No moves left — undo or restart'), findsOneWidget);
    expect(find.text('Great!'), findsOneWidget);
    expect(find.text('6 moves'), findsOneWidget);
    expect(find.text('Next level'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
  });
}
