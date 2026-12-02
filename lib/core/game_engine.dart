// Sahibi: AÇIK GÖREV (motor) — Issue #1. Saf Dart, Flutter'a bağımlı değil — test/game_engine_test.dart ile doğrulanır.
import 'models.dart';

/// Kurallar:
/// - Yalnız en üstteki top(lar) taşınır.
/// - Hedef tüp boşsa ya da en üst top aynı ColorId ise taşınabilir.
/// - Aynı renkteki ardışık üst toplar, hedefte yer olduğu kadar birlikte taşınır.
/// - Kazanma: her tüp ya boş ya da tubeCapacity kadar tek renk.
class GameEngine {
  GameEngine(Level level)
      : capacity = level.tubeCapacity,
        tubes = level.tubes.map((t) => List<ColorId>.from(t)).toList();

  final int capacity;
  final List<List<ColorId>> tubes;
  final List<Move> history = [];

  bool canMove(int from, int to) => throw UnimplementedError('motor görevi');

  /// Geçerliyse taşır, history'e ekler ve true döner.
  bool move(int from, int to) => throw UnimplementedError('motor görevi');

  bool undo() => throw UnimplementedError('motor görevi');

  bool get isSolved => throw UnimplementedError('motor görevi');
}
