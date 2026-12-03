// Issue #10. Sounds ve GameScreen ses tetiklemeleri testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/core/sounds.dart';
import 'package:tupte_sen/game/game_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Sounds.instance.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    Sounds.instance.resetForTesting();
  });

  group('GameSound sözleşmesi', () {
    test('assetPath doğru yolu verir ve assets/ öneki içermez', () {
      expect(GameSound.secim.assetPath, 'sounds/secim.ogg');
      expect(GameSound.birak.assetPath, 'sounds/birak.ogg');
      expect(GameSound.hata.assetPath, 'sounds/hata.ogg');
      expect(GameSound.geriAl.assetPath, 'sounds/geri_al.ogg');
      expect(GameSound.tupTamam.assetPath, 'sounds/tup_tamam.ogg');
      expect(GameSound.kazan.assetPath, 'sounds/kazan.ogg');

      for (final sound in GameSound.values) {
        expect(sound.assetPath.startsWith('assets/'), isFalse);
        expect(sound.assetPath.endsWith('.ogg'), isTrue);
      }
    });
  });

  group('Sounds tercih yönetimi', () {
    test('varsayılan olarak ses açıktır', () async {
      expect(await Sounds.instance.isOn(), isTrue);
      expect(Sounds.instance.enabled.value, isTrue);
    });

    test('load kayıtlı sound_on tercihini okur', () async {
      SharedPreferences.setMockInitialValues({'sound_on': false});
      await Sounds.instance.load();
      expect(Sounds.instance.enabled.value, isFalse);
      expect(await Sounds.instance.isOn(), isFalse);
    });

    test('setOn tercihi günceller ve kalıcı olarak yazar', () async {
      await Sounds.instance.setOn(false);
      expect(Sounds.instance.enabled.value, isFalse);
      expect(await Sounds.instance.isOn(), isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('sound_on'), isFalse);

      await Sounds.instance.setOn(true);
      expect(await Sounds.instance.isOn(), isTrue);
      expect(prefs.getBool('sound_on'), isTrue);
    });
  });

  group('Sounds.play', () {
    test('ses açıkken doğru assetPath ile çağrılır, kapalıyken çağrılmaz',
        () async {
      final playedAssets = <String>[];
      Sounds.instance.player = (assetPath) async {
        playedAssets.add(assetPath);
      };

      await Sounds.instance.play(GameSound.secim);
      await Sounds.instance.play(GameSound.geriAl);
      expect(playedAssets, ['sounds/secim.ogg', 'sounds/geri_al.ogg']);

      playedAssets.clear();
      await Sounds.instance.setOn(false);
      await Sounds.instance.play(GameSound.birak);
      expect(playedAssets, isEmpty);

      await Sounds.instance.setOn(true);
      await Sounds.instance.play(GameSound.birak);
      expect(playedAssets, ['sounds/birak.ogg']);
    });

    test('eklenti yokken veya çalıcı hata fırlattığında sessizce geçer',
        () async {
      await expectLater(Sounds.instance.play(GameSound.hata), completes);

      Sounds.instance.player = (_) async {
        throw StateError('test hatası');
      };
      await expectLater(Sounds.instance.play(GameSound.hata), completes);
    });
  });

  group('GameScreen ses tetiklemeleri', () {
    Finder tube(int i) => find.byKey(ValueKey('tube-$i'));

    List<GameSound> capturePlayedSounds() {
      final played = <GameSound>[];
      Sounds.instance.player = (assetPath) async {
        played.add(
          GameSound.values.singleWhere((s) => s.assetPath == assetPath),
        );
      };
      return played;
    }

    testWidgets(
      'geçerli hamlede secim ve birak, geri almada yalnız geçmiş varken geriAl çalar',
      (tester) async {
        final played = capturePlayedSounds();

        await tester.pumpWidget(
          const MaterialApp(
            home: GameScreen(
              level: Level(
                number: 1,
                tubeCapacity: 4,
                tubes: [
                  [0, 1],
                  [1],
                  [],
                ],
              ),
            ),
          ),
        );

        // Geçmiş boşken geri al devre dışıdır; ses çalınmaz.
        await tester.tap(find.widgetWithIcon(IconButton, Icons.undo));
        await tester.pumpAndSettle();
        expect(played, isEmpty);

        // Boş tüpe dokunmak ses çalmaz.
        await tester.tap(tube(2));
        await tester.pumpAndSettle();
        expect(played, isEmpty);

        // Tüp 0'ı seç ve boş tüp 2'ye bırak (tamamlamaz) -> [secim, birak].
        await tester.tap(tube(0));
        await tester.pumpAndSettle();
        await tester.tap(tube(2));
        await tester.pumpAndSettle();
        expect(played, [GameSound.secim, GameSound.birak]);

        // Geri al -> geriAl.
        await tester.tap(find.widgetWithIcon(IconButton, Icons.undo));
        await tester.pumpAndSettle();
        expect(played, [GameSound.secim, GameSound.birak, GameSound.geriAl]);
      },
    );

    testWidgets('geçersiz hamlede hata sesi çalar', (tester) async {
      final played = capturePlayedSounds();

      await tester.pumpWidget(
        const MaterialApp(
          home: GameScreen(
            level: Level(
              number: 2,
              tubeCapacity: 2,
              tubes: [
                [0],
                [1],
                [],
              ],
            ),
          ),
        ),
      );

      // Tüp 0=[0] seçilip farklı renkli tüp 1=[1]'e dokunulunca -> [secim, hata].
      await tester.tap(tube(0));
      await tester.pumpAndSettle();
      await tester.tap(tube(1));
      await tester.pumpAndSettle();
      expect(played, [GameSound.secim, GameSound.hata]);
    });

    testWidgets(
      'tüp tamamlanınca tupTamam çalar, kazan sesini yalnız WinOverlay bir kez çalar',
      (tester) async {
        final played = capturePlayedSounds();

        await tester.pumpWidget(
          const MaterialApp(
            home: GameScreen(
              level: Level(
                number: 3,
                tubeCapacity: 2,
                tubes: [
                  [0],
                  [0],
                ],
              ),
            ),
          ),
        );

        await tester.tap(tube(0));
        await tester.pumpAndSettle();
        await tester.tap(tube(1));
        await tester.pumpAndSettle();

        // #40: kazanınca WinOverlay açılır; kazan sesini GameScreen değil WinOverlay çalar (tek kez).
        expect(find.text('Harika!'), findsOneWidget);
        expect(played, [GameSound.secim, GameSound.tupTamam, GameSound.kazan]);
      },
    );

    testWidgets('ses kapalıyken oyun hamlelerinde ses çalınmaz',
        (tester) async {
      final played = capturePlayedSounds();
      await Sounds.instance.setOn(false);

      await tester.pumpWidget(
        const MaterialApp(
          home: GameScreen(
            level: Level(
              number: 4,
              tubeCapacity: 4,
              tubes: [
                [0, 1],
                [1],
                [],
              ],
            ),
          ),
        ),
      );

      await tester.tap(tube(0));
      await tester.pumpAndSettle();
      await tester.tap(tube(2));
      await tester.pumpAndSettle();
      expect(played, isEmpty);
    });
  });
}
