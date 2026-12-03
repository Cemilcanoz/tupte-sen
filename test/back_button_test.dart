// Issue #39: GameScreen geri tuşu ve çıkış onay diyaloğu testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/game/game_screen.dart';

void main() {
  // Başlangıç sayfası üzerinden GameScreen'i Navigator'a push eder.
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

  testWidgets('hamle yokken geri tuşu doğrudan çıkarır', (tester) async {
    final results = await open(
      tester,
      const Level(number: 1, tubes: [
        [0, 1],
        [1],
        []
      ]),
    );

    expect(find.byType(GameScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Seviyeden çıkılsın mı?'), findsNothing);
    expect(find.byType(GameScreen), findsNothing);
    expect(results, [null]);
  });

  testWidgets('hamle yapınca geri tuşu onay açar, Vazgeç bırakır, Çık kapatır',
      (tester) async {
    final results = await open(
      tester,
      const Level(number: 2, tubes: [
        [0, 1],
        [],
        [1, 0]
      ]),
    );

    // İki tüpe dokunarak bir hamle yap (0 -> 1).
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Seviyeden çıkılsın mı?'), findsOneWidget);
    expect(find.text('İlerlemen kaydedilmez.'), findsOneWidget);
    expect(find.text('Vazgeç'), findsOneWidget);
    expect(find.text('Çık'), findsOneWidget);

    // Vazgeç seçilince oyunda kalır.
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(find.text('Seviyeden çıkılsın mı?'), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(results, isEmpty);

    // Tekrar geri tuşu ve Çık seçilince ekran kapanır (kazanma yok).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çık'));
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsNothing);
    expect(results, [false]);
  });

  testWidgets('AppBar geri oku da hamle varken onay diyaloğu açar',
      (tester) async {
    final results = await open(
      tester,
      const Level(number: 3, tubes: [
        [0, 1],
        [],
        [1, 0]
      ]),
    );

    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Seviyeden çıkılsın mı?'), findsOneWidget);
    await tester.tap(find.text('Çık'));
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsNothing);
    expect(results, [false]);
  });

  testWidgets('kazanınca Sonraki seviye ve geri tuşu engellenmez',
      (tester) async {
    const winLevel = Level(number: 1, tubes: [
      [0, 0, 0, 1],
      [1, 1, 1],
      [0]
    ]);
    final results = await open(tester, winLevel);

    // Seviyeyi çöz: 0 -> 1, 2 -> 0.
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

    expect(find.text('Seviyeden çıkılsın mı?'), findsNothing);
    expect(find.byType(GameScreen), findsNothing);
    expect(results, [true]);

    // Tekrar açıp çözünce sistem geri tuşu da diyalogsuz çıkarır.
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    await tester.tap(tube(0));
    await tester.pumpAndSettle();
    await tester.tap(tube(1));
    await tester.pumpAndSettle();
    await tester.tap(tube(2));
    await tester.pumpAndSettle();
    await tester.tap(tube(0));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Seviyeden çıkılsın mı?'), findsNothing);
    expect(find.byType(GameScreen), findsNothing);
  });
}
