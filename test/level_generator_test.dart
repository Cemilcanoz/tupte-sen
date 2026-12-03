// Seviye üretici ve çözücü birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/game_engine.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/levels/level_generator.dart';

void main() {
  final gen = LevelGenerator();

  test('ilk 200 seviye çözülebilir', () {
    for (var n = 1; n <= 200; n++) {
      final level = gen.generate(n);
      expect(
        gen.isSolvable(level),
        isTrue,
        reason: 'Seviye $n çözülebilir olmalı',
      );
    }
  });

  test('determinizm: aynı numara her seferinde birebir aynı tüpleri verir', () {
    for (final n in [1, 5, 10, 11, 25, 31, 60, 80, 81, 130, 200]) {
      final a = LevelGenerator().generate(n);
      final b = LevelGenerator().generate(n);
      expect(a.number, n);
      expect(a.tubeCapacity, b.tubeCapacity);
      expect(a.tubes, b.tubes);
    }
  });

  test('yapı ve zorluk eğrisi kurallara uyar, baştan çözülmüş değildir', () {
    var prevColors = 3;
    for (var n = 1; n <= 200; n++) {
      final level = gen.generate(n);
      expect(level.number, n);
      expect(level.tubeCapacity, 4);

      final colors = level.colorCount;
      if (n <= 10) {
        expect(colors, 3);
      } else if (n <= 30) {
        expect(colors, inInclusiveRange(4, 5));
      } else if (n <= 80) {
        expect(colors, inInclusiveRange(6, 8));
      } else {
        expect(colors, inInclusiveRange(9, 12));
      }
      expect(colors, greaterThanOrEqualTo(prevColors));
      prevColors = colors;

      // Tüp sayısı = renk + 2 ve son iki tüp boş.
      expect(level.tubes.length, colors + 2);
      expect(level.tubes[colors], isEmpty);
      expect(level.tubes[colors + 1], isEmpty);

      // Dolu tüpler 4 toplu olmalı ve hiçbiri baştan tek renk olmamalı.
      final counts = <int, int>{};
      for (var i = 0; i < colors; i++) {
        final t = level.tubes[i];
        expect(t.length, 4);
        expect(t.every((c) => c == t.first), isFalse);
        for (final c in t) {
          counts[c] = (counts[c] ?? 0) + 1;
        }
      }

      // Her renkten tam 4 top bulunmalı.
      expect(counts.length, colors);
      for (var c = 0; c < colors; c++) {
        expect(counts[c], 4);
      }

      expect(GameEngine(level).isSolved, isFalse);
    }
  });

  test('çözücü doğruluğu: çözülemez, çözülmüş ve kısmi taşımalı seviyeler', () {
    // 2 renk, boş tüp yok ve karışık: hamle yok, çözülemez.
    const unsolvableNoEmpty = Level(
      number: 1,
      tubes: [
        [0, 1, 0, 1],
        [1, 0, 1, 0],
      ],
    );
    expect(gen.isSolvable(unsolvableNoEmpty), isFalse);

    // Boş tüpsüz ama 5 hamlede çözülen seviye: true. Aynı hamleleri GameEngine'de oynatıp
    // çözücünün motor kurallarıyla tutarlı olduğunu da doğrularız.
    const solvableNoEmpty = Level(
      number: 2,
      tubes: [
        [0, 1, 0, 1],
        [1, 0, 0],
        [1],
      ],
    );
    expect(gen.isSolvable(solvableNoEmpty), isTrue);
    final engine = GameEngine(solvableNoEmpty);
    for (final (from, to) in [(0, 2), (0, 1), (0, 2), (1, 0), (1, 2)]) {
      expect(engine.move(from, to), isTrue, reason: '$from → $to');
    }
    expect(engine.isSolved, isTrue);

    // Zaten çözülmüş seviye: true.
    const alreadySolved = Level(
      number: 3,
      tubes: [
        [0, 0, 0, 0],
        [],
        [1, 1, 1, 1],
      ],
    );
    expect(gen.isSolvable(alreadySolved), isTrue);

    // Yalnız kısmi taşımayla (0'ları iki ayrı tüpe 1'er bölerek) çözülebilen seviye: true.
    const partialMoveNeeded = Level(
      number: 4,
      tubes: [
        [2, 2, 0, 0],
        [1, 1, 0],
        [3, 3, 0],
        [2, 2],
        [1, 1],
        [3, 3],
      ],
    );
    expect(gen.isSolvable(partialMoveNeeded), isTrue);
  });
}
