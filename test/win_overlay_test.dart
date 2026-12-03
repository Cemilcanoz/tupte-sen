// Issue #13. WinOverlay widget testleri: yıldızlar, geri çağrılar, azaltılmış hareket ve koyu tema.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/game/win_overlay.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTestApp({
    required int stars,
    VoidCallback? onNext,
    VoidCallback? onReplay,
    int? moves,
    ThemeData? theme,
    bool disableAnimations = false,
  }) {
    return MaterialApp(
      theme: theme ?? AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: WinOverlay(
          stars: stars,
          moves: moves,
          onNext: onNext ?? () {},
          onReplay: onReplay ?? () {},
        ),
      ),
    );
  }

  for (final count in [1, 2, 3]) {
    testWidgets('stars=$count için dolu yıldız sayısı $count olur',
        (tester) async {
      await tester.pumpWidget(buildTestApp(stars: count));
      await tester.pumpAndSettle();

      expect(find.text('Harika!'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(count));
      expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(3 - count));
    });
  }

  testWidgets('dolu yıldızlar 120 ms arayla sırayla belirir', (tester) async {
    await tester.pumpWidget(buildTestApp(stars: 3));
    expect(find.byKey(const ValueKey('win-confetti')), findsOneWidget);

    double starOpacity(int index) {
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byKey(ValueKey('win-star-$index-filled')),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      return fade.opacity.value;
    }

    // 60 ms: yalnız ilk yıldız belirmeye başlamıştır.
    await tester.pump(const Duration(milliseconds: 60));
    expect(starOpacity(0), greaterThan(0));
    expect(starOpacity(1), 0);
    expect(starOpacity(2), 0);

    // 180 ms: ikinci yıldız da başlamış, üçüncü henüz 0'dadır.
    await tester.pump(const Duration(milliseconds: 120));
    expect(starOpacity(0), greaterThan(0));
    expect(starOpacity(1), greaterThan(0));
    expect(starOpacity(2), 0);

    // 300 ms: üçüncü yıldız da belirmeye başlamıştır.
    await tester.pump(const Duration(milliseconds: 120));
    expect(starOpacity(2), greaterThan(0));

    await tester.pumpAndSettle();
    expect(starOpacity(0), 1);
    expect(starOpacity(1), 1);
    expect(starOpacity(2), 1);
  });

  testWidgets('düğmeler callback çağırır ve dokunma alanı en az 48 dp olur',
      (tester) async {
    var nextTapped = 0;
    var replayTapped = 0;

    await tester.pumpWidget(
      buildTestApp(
        stars: 3,
        moves: 14,
        onNext: () => nextTapped++,
        onReplay: () => replayTapped++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('14 hamle'), findsOneWidget);

    final nextButton = find.widgetWithText(FilledButton, 'Sonraki seviye');
    final replayButton = find.widgetWithText(TextButton, 'Tekrar oyna');
    expect(tester.getSize(nextButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(replayButton).height, greaterThanOrEqualTo(48));

    await tester.tap(nextButton);
    await tester.pump();
    expect(nextTapped, 1);
    expect(replayTapped, 0);

    await tester.tap(replayButton);
    await tester.pump();
    expect(nextTapped, 1);
    expect(replayTapped, 1);
  });

  testWidgets('moves verilmezse hamle metni gösterilmez', (tester) async {
    await tester.pumpWidget(buildTestApp(stars: 2));
    await tester.pumpAndSettle();

    expect(find.textContaining('hamle'), findsNothing);
  });

  testWidgets(
      'disableAnimations açıkken konfeti yok ve yıldızlar anında görünür',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(stars: 3, moves: 8, disableAnimations: true),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('win-confetti')), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(find.text('8 hamle'), findsOneWidget);
  });

  testWidgets('koyu temada hatasız render edilir ve tema renklerini kullanır',
      (tester) async {
    final darkTheme = AppTheme.dark();
    await tester.pumpWidget(
      buildTestApp(stars: 2, moves: 11, theme: darkTheme),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Harika!'), findsOneWidget);
    expect(find.text('11 hamle'), findsOneWidget);

    final filledStar = tester.widget<Icon>(
      find.byKey(const ValueKey('win-star-0-filled')),
    );
    final emptyStar = tester.widget<Icon>(
      find.byKey(const ValueKey('win-star-2-empty')),
    );
    final card = tester.widget<Card>(find.byKey(const ValueKey('win-card')));

    expect(filledStar.color, darkTheme.colorScheme.primary);
    expect(emptyStar.color, darkTheme.colorScheme.outline);
    expect(card.color, darkTheme.colorScheme.surfaceContainerHigh);
  });
}
