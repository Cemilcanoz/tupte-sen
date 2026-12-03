// Issue #37: İpucu mantığı, düğmesi, tüp vurgusu ve GameScreen entegrasyon testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/game_engine.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/game/game_screen.dart';
import 'package:tupte_sen/game/hint.dart';
import 'package:tupte_sen/levels/level_generator.dart';

void main() {
  group('findHint', () {
    test('çözülmüş durumda null döner', () {
      const tubes = <List<ColorId>>[
        [0, 0, 0, 0],
        [1, 1, 1, 1],
        [],
      ];
      expect(findHint(tubes, 4), isNull);
      expect(findHint(const [[], []], 4), isNull);
    });

    test('hiç geçerli hamle olmayan durumda null döner', () {
      const tubes = <List<ColorId>>[
        [1, 2, 0, 2],
        [1, 2, 1],
        [1, 0, 0, 0],
      ];
      final engine = GameEngine(const Level(number: 1, tubes: tubes));
      expect(engine.hasAnyMove, isFalse);
      expect(findHint(tubes, 4), isNull);
    });

    test('1-30. seviyelerde geçerli ve çözülebilir hamle döndürür', () {
      final generator = LevelGenerator();
      for (var n = 1; n <= 30; n++) {
        final level = generator.generate(n);
        final engine = GameEngine(level);
        final hint = findHint(engine.tubes, engine.capacity);

        expect(hint, isNotNull, reason: 'Seviye $n için ipucu bulunmalı');
        expect(
          engine.canMove(hint!.from, hint.to),
          isTrue,
          reason: 'Seviye $n ipucu hamlesi geçerli olmalı',
        );
        expect(engine.move(hint.from, hint.to), isTrue);

        final afterMove = Level(
          number: n,
          tubes: engine.tubes,
          tubeCapacity: engine.capacity,
        );
        expect(
          generator.isSolvable(afterMove),
          isTrue,
          reason: 'Seviye $n hamle sonrası çözülebilir kalmalı',
        );
      }
    });

    test('lastMove verildiğinde tam tersini önermez', () {
      // 0 → 1 hamlesinden hemen sonraki durum; 1 → 0 hamlesi normalde en yüksek puanlıdır.
      const tubes = <List<ColorId>>[
        [2, 1],
        [0, 2, 1, 1],
        [0, 0, 0],
        [2, 2, 1],
        [],
      ];
      const last = Move(0, 1, 1);

      final withoutLast = findHint(tubes, 4);
      expect(withoutLast, isNotNull);
      expect(withoutLast!.from, 1);
      expect(withoutLast.to, 0);

      final withLast = findHint(tubes, 4, lastMove: last);
      expect(withLast, isNotNull);
      expect(withLast!.from == last.to && withLast.to == last.from, isFalse);
    });
  });

  group('İpucu widget testleri', () {
    testWidgets('HintButton kalan hakkı gösterir ve 0 hakta devre dışı kalır',
        (tester) async {
      var pressed = 0;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: HintButton(remaining: 2, onPressed: () => pressed++),
        ),
      ));

      expect(find.text('2'), findsOneWidget);
      final enabledBtn = tester.widget<IconButton>(find.byType(IconButton));
      expect(enabledBtn.onPressed, isNotNull);
      await tester.tap(find.byType(HintButton));
      expect(pressed, 1);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: HintButton(remaining: 0, onPressed: () => pressed++),
        ),
      ));

      expect(find.text('0'), findsOneWidget);
      final disabledBtn = tester.widget<IconButton>(find.byType(IconButton));
      expect(disabledBtn.onPressed, isNull);
    });

    testWidgets(
        'HintHighlight.forTube hamledeki tüpte vurgu gösterir ve 1 sn sonra kalkar',
        (tester) async {
      const move = Move(0, 2, 1);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              for (var i = 0; i < 3; i++)
                KeyedSubtree(
                  key: ValueKey('wrap-$i'),
                  child: HintHighlight.forTube(
                    tubeIndex: i,
                    move: move,
                    child: const SizedBox(width: 48, height: 100),
                  ),
                ),
            ],
          ),
        ),
      ));

      Finder frameIn(int i) => find.descendant(
            of: find.byKey(ValueKey('wrap-$i')),
            matching: find.byKey(const ValueKey('hint-highlight-frame')),
          );

      expect(frameIn(0), findsOneWidget);
      expect(frameIn(1), findsNothing);
      expect(frameIn(2), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('hint-highlight-frame')), findsNothing);
    });

    testWidgets(
        'GameScreen ipucu hakkını düşürür, 3 basışta kapatır ve yeniden başlatınca sıfırlar',
        (tester) async {
      const level = Level(
        number: 1,
        tubes: [
          [0, 0, 0, 1],
          [1, 1, 1, 0],
          [],
        ],
      );
      await tester
          .pumpWidget(const MaterialApp(home: GameScreen(level: level)));

      final hintBtn = find.byType(HintButton);
      final hintIconBtn = find.descendant(
        of: hintBtn,
        matching: find.byType(IconButton),
      );
      Finder badgeText(String s) =>
          find.descendant(of: hintBtn, matching: find.text(s));

      expect(badgeText('3'), findsOneWidget);
      expect(tester.widget<IconButton>(hintIconBtn).onPressed, isNotNull);

      // 1. basış: hak 3 → 2 düşer ve iki tüp vurgulanır.
      await tester.tap(hintBtn);
      await tester.pump();
      expect(badgeText('2'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('hint-highlight-frame')),
        findsNWidgets(2),
      );
      await tester.pumpAndSettle();

      // 2. ve 3. basış sonrası düğme devre dışı kalır.
      await tester.tap(hintBtn);
      await tester.pumpAndSettle();
      expect(badgeText('1'), findsOneWidget);

      await tester.tap(hintBtn);
      await tester.pumpAndSettle();
      expect(badgeText('0'), findsOneWidget);
      expect(tester.widget<IconButton>(hintIconBtn).onPressed, isNull);

      // Yeniden başlatınca hak 3'e döner ve düğme etkinleşir.
      await tester.tap(find.widgetWithIcon(IconButton, Icons.refresh));
      await tester.pumpAndSettle();
      expect(badgeText('3'), findsOneWidget);
      expect(tester.widget<IconButton>(hintIconBtn).onPressed, isNotNull);
    });

    testWidgets('çözülemez durumda ipucu hakkı düşmez', (tester) async {
      const stuckLevel = Level(
        number: 2,
        tubes: [
          [1, 2, 0, 2],
          [1, 2, 1],
          [1, 0, 0, 0],
        ],
      );
      await tester.pumpWidget(
        const MaterialApp(home: GameScreen(level: stuckLevel)),
      );

      final hintBtn = find.byType(HintButton);
      await tester.tap(hintBtn);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: hintBtn, matching: find.text('3')),
        findsOneWidget,
      );
    });
  });
}
