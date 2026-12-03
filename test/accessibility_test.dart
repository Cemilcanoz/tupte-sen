import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/game/game_screen.dart';
import 'package:tupte_sen/game/stuck_banner.dart';
import 'package:tupte_sen/game/win_overlay.dart';
import 'package:tupte_sen/levels/level_select_screen.dart';
import 'package:tupte_sen/onboarding/onboarding_screen.dart';
import 'package:tupte_sen/photos/settings_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget wrap(
    Widget child, {
    ThemeMode mode = ThemeMode.light,
    double textScale = 1.0,
    bool disableAnimations = false,
  }) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: inner!,
      ),
      home: child,
    );
  }

  testWidgets('GameScreen tüplerde anlamlı Semantics etiketi ve seçili/tamamlandı durumu verir',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(wrap(
        const GameScreen(
          level: Level(
            number: 1,
            tubes: [
              [0, 1],
              [1, 1, 1, 1],
              [],
            ],
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byKey(const ValueKey('tube-0'))).label,
        '1. tüp, 2 top, en üst mavi',
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('tube-1'))).label,
        '2. tüp, 4 top, en üst mavi, tamamlandı',
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('tube-2'))).label,
        '3. tüp, boş',
      );

      // İlk tüpe dokununca "seçili" eklenir.
      await tester.tap(find.byKey(const ValueKey('tube-0')));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(const ValueKey('tube-0'))).label,
        '1. tüp, 2 top, en üst mavi, seçili',
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('14 tüplü seviyede tüm tüplerin dokunma alanı en az 48x48 dp olur',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final tubes = [
      for (var i = 0; i < 12; i++) [i % 6, (i + 1) % 6, (i + 2) % 6, i % 6],
      <int>[],
      <int>[],
    ];

    await tester.pumpWidget(wrap(
      GameScreen(level: Level(number: 50, tubes: tubes)),
      disableAnimations: true,
    ));
    await tester.pumpAndSettle();

    for (var i = 0; i < 14; i++) {
      final size = tester.getSize(find.byKey(ValueKey('tube-$i')));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('LevelSelectScreen açık, sıradaki ve kilitli seviye Semantics etiketleri doğru',
      (tester) async {
    SharedPreferences.setMockInitialValues({'highest_unlocked': 2});
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(wrap(const LevelSelectScreen()));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byKey(const ValueKey('level-1'))).label,
        'Seviye 1',
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('level-2'))).label,
        'Seviye 2, sıradaki',
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('level-3'))).label,
        'Kilitli seviye 3',
      );
    } finally {
      handle.dispose();
    }
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('1.3x büyük yazı ölçeğinde dar ekranda taşma olmaz (${mode.name})',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final screens = <Widget>[
        const OnboardingScreen(),
        const LevelSelectScreen(),
        const SettingsScreen(),
        const GameScreen(
          level: Level(number: 3, tubes: [
            [1, 2, 0, 2],
            [1, 2, 1, 0],
            [1, 0, 0],
          ]),
        ),
        Scaffold(
          bottomNavigationBar: StuckBanner(
            visible: true,
            onUndo: () {},
            onRestart: () {},
          ),
          body: const SizedBox.shrink(),
        ),
        WinOverlay(
          stars: 2,
          moves: 9,
          onNext: () {},
          onReplay: () {},
        ),
      ];

      for (final screen in screens) {
        await tester.pumpWidget(wrap(
          screen,
          mode: mode,
          textScale: 1.3,
          disableAnimations: true,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
