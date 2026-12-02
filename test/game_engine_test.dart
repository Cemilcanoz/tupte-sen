// Motor görevi. Motor bitince hepsi geçmeli: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/game_engine.dart';
import 'package:tupte_sen/core/models.dart';

void main() {
  Level lvl(List<List<int>> t) => Level(number: 1, tubes: t, tubeCapacity: 4);

  test('boş tüpe taşınabilir', () {
    final e = GameEngine(lvl([[0, 1], []]));
    expect(e.move(0, 1), isTrue);
    expect(e.tubes, [[0], [1]]);
  });

  test('farklı renk üstüne taşınamaz', () {
    final e = GameEngine(lvl([[0], [1]]));
    expect(e.canMove(0, 1), isFalse);
  });

  test('aynı renkli üst toplar birlikte taşınır, geri alınır', () {
    final e = GameEngine(lvl([[1, 0, 0], [0]]));
    expect(e.move(0, 1), isTrue);
    expect(e.tubes, [[1], [0, 0, 0]]);
    expect(e.undo(), isTrue);
    expect(e.tubes, [[1, 0, 0], [0]]);
  });

  test('kazanma kontrolü', () {
    expect(GameEngine(lvl([[0, 0, 0, 0], [], [1, 1, 1, 1]])).isSolved, isTrue);
    expect(GameEngine(lvl([[0, 0, 0, 1], [1, 1, 1, 0]])).isSolved, isFalse);
  });

  test('hedefte yer kadar top taşınır', () {
    final e = GameEngine(lvl([[0, 0, 0], [1, 0, 0]]));
    expect(e.move(0, 1), isTrue);
    expect(e.tubes, [[0, 0], [1, 0, 0, 0]]);
    expect(e.history.single.count, 1);
    expect(e.undo(), isTrue);
    expect(e.tubes, [[0, 0, 0], [1, 0, 0]]);
  });

  test('dolu tüpe, boş tüpten ve kendine taşınamaz', () {
    final e = GameEngine(lvl([[0, 0, 0, 0], [0], []]));
    expect(e.canMove(1, 0), isFalse);
    expect(e.canMove(2, 1), isFalse);
    expect(e.canMove(1, 1), isFalse);
    expect(e.canMove(0, 5), isFalse);
    expect(e.move(1, 0), isFalse);
    expect(e.history, isEmpty);
  });

  test('geçmiş yokken geri alma false döner', () {
    expect(GameEngine(lvl([[0]])).undo(), isFalse);
  });

  test('seviye verisi kopyalanır, motor onu değiştirmez', () {
    final level = lvl([[0, 1], []]);
    GameEngine(level).move(0, 1);
    expect(level.tubes, [[0, 1], []]);
  });

  test('yarım dolu tek renk tüp kazandırmaz', () {
    expect(GameEngine(lvl([[0, 0], [0, 0]])).isSolved, isFalse);
  });

  test('hamle kalmayınca hasAnyMove false', () {
    // Boş tüp yok, tüm tüpler dolu ve üst renkler farklı.
    expect(GameEngine(lvl([[0, 1, 0, 1], [1, 0, 1, 0]])).hasAnyMove, isFalse);
  });

  test('boş tüp ya da aynı renk üstü varsa hasAnyMove true', () {
    expect(GameEngine(lvl([[0, 1, 0, 1], [1, 0, 1, 0], []])).hasAnyMove, isTrue);
    expect(GameEngine(lvl([[0, 1, 0, 1], [1, 0, 1]])).hasAnyMove, isTrue);
  });
}
