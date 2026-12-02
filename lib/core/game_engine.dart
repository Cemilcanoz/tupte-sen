// Sahibi: Serdar (Issue #1). Saf Dart, Flutter'a bağımlı değil — test/game_engine_test.dart ile doğrulanır.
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

  bool _valid(int i) => i >= 0 && i < tubes.length;

  /// [tube] tüpünün üstündeki aynı renkli ardışık top sayısı.
  int topRunLength(int tube) {
    final t = tubes[tube];
    if (t.isEmpty) return 0;
    var n = 1;
    while (n < t.length && t[t.length - 1 - n] == t.last) {
      n++;
    }
    return n;
  }

  bool canMove(int from, int to) {
    if (!_valid(from) || !_valid(to) || from == to) return false;
    final src = tubes[from];
    final dst = tubes[to];
    if (src.isEmpty || dst.length >= capacity) return false;
    return dst.isEmpty || dst.last == src.last;
  }

  /// Geçerliyse taşır, history'e ekler ve true döner.
  bool move(int from, int to) {
    if (!canMove(from, to)) return false;
    final src = tubes[from];
    final dst = tubes[to];
    final count = [topRunLength(from), capacity - dst.length].reduce((a, b) => a < b ? a : b);
    dst.addAll(src.sublist(src.length - count));
    src.removeRange(src.length - count, src.length);
    history.add(Move(from, to, count));
    return true;
  }

  bool undo() {
    if (history.isEmpty) return false;
    final m = history.removeLast();
    final dst = tubes[m.to];
    tubes[m.from].addAll(dst.sublist(dst.length - m.count));
    dst.removeRange(dst.length - m.count, dst.length);
    return true;
  }

  /// Tüp tamamlandı mı: dolu ve tek renk.
  bool isTubeComplete(int tube) {
    final t = tubes[tube];
    return t.length == capacity && t.every((c) => c == t.first);
  }

  /// En az bir geçerli hamle var mı. Yoksa oyuncu sıkışmıştır (geri al / yeniden başla).
  bool get hasAnyMove {
    for (var from = 0; from < tubes.length; from++) {
      for (var to = 0; to < tubes.length; to++) {
        if (canMove(from, to)) return true;
      }
    }
    return false;
  }

  bool get isSolved =>
      List.generate(tubes.length, (i) => i).every((i) => tubes[i].isEmpty || isTubeComplete(i));
}
