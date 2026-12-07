// Issue #55: GameScreen üzerinde BallFlight entegrasyon testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/game/ball_flight.dart';
import 'package:tupte_sen/game/game_screen.dart';
import 'package:tupte_sen/game/hint.dart';

void main() {
  Finder tube(int i) => find.byKey(ValueKey('tube-$i'));

  List<Opacity> tubeOpacities(WidgetTester tester, int i) => tester
      .widgetList<Opacity>(
        find.descendant(of: tube(i), matching: find.byType(Opacity)),
      )
      .toList();

  testWidgets('hamleden hemen sonra BallFlight var, 400 ms sonra yok',
      (tester) async {
    const level = Level(number: 1, tubes: [
      [0, 1],
      [1],
      [],
    ]);
    await tester.pumpWidget(const MaterialApp(home: GameScreen(level: level)));

    await tester.tap(tube(0));
    await tester.pump();
    expect(find.byType(BallFlight), findsNothing);

    await tester.tap(tube(1));
    await tester.pump();
    expect(find.byType(BallFlight), findsOneWidget);

    // Uçuş sürerken hedefteki inen üst top opaklık 0 ile yer tutar.
    final duringOpacities = tubeOpacities(tester, 1);
    expect(duringOpacities.length, 2);
    expect(duringOpacities.first.opacity, 1);
    expect(duringOpacities.last.opacity, 0);

    // Ticker başlangıç karesi + 400 ms sonra uçuş biter ve top görünür olur.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BallFlight), findsNothing);

    final afterOpacities = tubeOpacities(tester, 1);
    expect(afterOpacities.every((o) => o.opacity == 1), isTrue);
  });

  testWidgets('uçuş sırasında başka tüpe dokunmak hamle yapmaz',
      (tester) async {
    const level = Level(number: 2, tubes: [
      [0, 1],
      [1],
      [0],
      [],
    ]);
    await tester.pumpWidget(const MaterialApp(home: GameScreen(level: level)));

    await tester.tap(tube(0));
    await tester.pump();
    await tester.tap(tube(1));
    await tester.pump();
    expect(find.byType(BallFlight), findsOneWidget);

    // Uçuş sürerken 2 → 0 hamlesini dene; yok sayılmalı.
    await tester.tap(tube(2));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(tube(0));
    await tester.pump(const Duration(milliseconds: 40));

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BallFlight), findsNothing);

    // Yalnız tek hamle yapılmış olmalı: tek geri al ile geçmiş boşalır.
    final undoBtn = find.widgetWithIcon(IconButton, Icons.undo);
    expect(tester.widget<IconButton>(undoBtn).onPressed, isNotNull);
    await tester.tap(undoBtn);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(undoBtn).onPressed, isNull);
  });

  testWidgets('uçuş sırasında geri al uçuşu kaldırır ve hamleyi geri alır',
      (tester) async {
    const level = Level(number: 3, tubes: [
      [0, 1],
      [1],
      [],
    ]);
    await tester.pumpWidget(const MaterialApp(home: GameScreen(level: level)));

    await tester.tap(tube(0));
    await tester.pump();
    await tester.tap(tube(1));
    await tester.pump();
    expect(find.byType(BallFlight), findsOneWidget);

    final undoBtn = find.widgetWithIcon(IconButton, Icons.undo);
    await tester.tap(undoBtn);
    await tester.pump();

    expect(find.byType(BallFlight), findsNothing);
    expect(tester.widget<IconButton>(undoBtn).onPressed, isNull);
    expect(tubeOpacities(tester, 0).length, 2);
    expect(tubeOpacities(tester, 1).length, 1);
    expect(tubeOpacities(tester, 1).single.opacity, 1);
  });

  testWidgets('uçuş sırasında yeniden başlat ve ipucu uçuşu anında iptal eder',
      (tester) async {
    const level = Level(number: 4, tubes: [
      [0, 0, 0, 1],
      [1, 1, 1],
      [0],
      [],
    ]);
    await tester.pumpWidget(const MaterialApp(home: GameScreen(level: level)));

    // 0 → 3 (boş tüp) hamlesi başlat, uçuş sürerken ipucuna bas.
    await tester.tap(tube(0));
    await tester.pump();
    await tester.tap(tube(3));
    await tester.pump();
    expect(find.byType(BallFlight), findsOneWidget);

    await tester.tap(find.byType(HintButton));
    await tester.pump();
    expect(find.byType(BallFlight), findsNothing);
    expect(tubeOpacities(tester, 3).single.opacity, 1);

    // Yeni bir uçuş başlat, uçuş sürerken yeniden başlata bas.
    await tester.tap(tube(3));
    await tester.pump();
    await tester.tap(tube(1));
    await tester.pump();
    expect(find.byType(BallFlight), findsOneWidget);

    await tester.tap(find.widgetWithIcon(IconButton, Icons.refresh));
    await tester.pump();
    expect(find.byType(BallFlight), findsNothing);
    expect(tubeOpacities(tester, 3), isEmpty);
  });

  testWidgets('çoklu top taşındığında tek top uçar, diğerleri hedefte görünür',
      (tester) async {
    const level = Level(
        number: 5,
        tubes: [
          [0, 1, 1],
          [],
          [0, 0, 0, 1, 1],
        ],
        tubeCapacity: 5);
    await tester.pumpWidget(const MaterialApp(home: GameScreen(level: level)));

    await tester.tap(tube(0));
    await tester.pump();
    await tester.tap(tube(1));
    await tester.pump();

    expect(find.byType(BallFlight), findsOneWidget);
    final opacities = tubeOpacities(tester, 1);
    expect(opacities.length, 2);
    expect(opacities[0].opacity, 1);
    expect(opacities[1].opacity, 0);
  });

  testWidgets('disableAnimations açıkken BallFlight ilk karede biter',
      (tester) async {
    const level = Level(number: 6, tubes: [
      [0, 1],
      [1],
      [],
    ]);
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: GameScreen(level: level),
        ),
      ),
    );

    await tester.tap(tube(0));
    await tester.pump();
    await tester.tap(tube(1));
    await tester.pump();

    // İlk karede top doğrudan hedef konuma çizilir ve onDone tetiklenir.
    final flightFinder = find.byType(BallFlight);
    expect(flightFinder, findsOneWidget);
    final targetBallBox =
        find.descendant(of: tube(1), matching: find.byType(SizedBox)).last;
    expect(
      tester.getTopLeft(flightFinder),
      offsetMoreOrLessEquals(tester.getTopLeft(targetBallBox), epsilon: 0.01),
    );

    // Süre ilerletmeden sonraki karede katman kalkmış ve top görünür olmalı.
    await tester.pump();
    expect(find.byType(BallFlight), findsNothing);
    expect(tubeOpacities(tester, 1).last.opacity, 1);
  });
}
