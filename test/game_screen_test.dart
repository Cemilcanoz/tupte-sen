// Sahibi: Serdar (Issue #2). GameScreen: seç-bırak, geri al, kazanınca pop(true).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/game/game_screen.dart';

void main() {
  Future<List<bool?>> open(WidgetTester tester, Level level) async {
    final results = <bool?>[];
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => results.add(await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => GameScreen(level: level)),
            )),
            child: const Text('aç'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    return results;
  }

  Finder tube(int i) => find.byKey(ValueKey('tube-$i'));

  testWidgets('tüpler çizilir, geri al başta kapalı', (tester) async {
    await open(tester, const Level(number: 7, tubes: [[0, 1], [1], []]));
    expect(find.text('Seviye 7'), findsOneWidget);
    expect(tube(0), findsOneWidget);
    expect(tube(2), findsOneWidget);
    final undo = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.undo));
    expect(undo.onPressed, isNull);
  });

  testWidgets('kazanınca WinOverlay çıkar, Sonraki seviye true ile döner', (tester) async {
    final results = await open(tester, const Level(number: 1, tubes: [[0, 0, 0, 1], [1, 1, 1], [0]]));
    // 0 → 1: kırmızı top mavilerin üstüne; 2 → 0: tek 0 topu 0'ların üstüne.
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();
    await tester.tap(tube(2));
    await tester.pumpAndSettle();
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    expect(find.text('Harika!'), findsOneWidget);
    await tester.tap(find.text('Sonraki seviye'));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('geri al hamleyi geri çevirir, yeniden başlat sıfırlar', (tester) async {
    await open(tester, const Level(number: 2, tubes: [[0, 1], [], [1, 0]]));
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();
    final undoBtn = find.widgetWithIcon(IconButton, Icons.undo);
    expect(tester.widget<IconButton>(undoBtn).onPressed, isNotNull);
    await tester.tap(undoBtn);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(undoBtn).onPressed, isNull);

    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.refresh));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(undoBtn).onPressed, isNull);
  });

  testWidgets('hamle kalmayınca uyarı şeridi çıkar, geri alınca kaybolur', (tester) async {
    // Tek geçerli hamle 1 → 2; sonrasında hiç hamle kalmaz.
    await open(tester, const Level(number: 3, tubes: [[1, 2, 0, 2], [1, 2, 1, 0], [1, 0, 0]]));
    expect(find.byKey(const ValueKey('stuck-banner')), findsNothing);
    await tester.tap(tube(1));
    await tester.pumpAndSettle();
    await tester.tap(tube(2));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stuck-banner')), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stuck-banner')), findsNothing);
  });

  testWidgets('kazanınca onSolved bir kez çağrılır, Tekrar oyna tahtayı sıfırlar', (tester) async {
    var solved = 0;
    await tester.pumpWidget(MaterialApp(
      home: GameScreen(
        level: const Level(number: 4, tubes: [[0, 0, 0, 1], [1, 1, 1], [0]]),
        onSolved: () => solved++,
      ),
    ));
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();
    await tester.tap(tube(2));
    await tester.pumpAndSettle();
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    expect(solved, 1);
    expect(find.text('2 hamle'), findsOneWidget);
    // 2 renk → par 7; 2 hamle → 3 yıldız.
    expect(find.byKey(const ValueKey('win-star-2-filled')), findsOneWidget);

    await tester.tap(find.text('Tekrar oyna'));
    await tester.pumpAndSettle();
    expect(find.text('Harika!'), findsNothing);
    final undo = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.undo));
    expect(undo.onPressed, isNull);
    expect(solved, 1);
  });
}
