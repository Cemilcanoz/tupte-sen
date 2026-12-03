// Sahibi: Samet. Saf Dart. Aynı levelNumber her zaman aynı seviyeyi üretmeli (Random(seed)).
import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import '../core/models.dart';

class LevelGenerator {
  static const int _capacity = 4;
  static const int _defaultMaxNodes = 300000;

  /// Seviye numarasına göre deterministik renk sayısı eğrisi.
  static int colorCountFor(int levelNumber) {
    if (levelNumber <= 10) return 3;
    if (levelNumber <= 30) return levelNumber <= 20 ? 4 : 5;
    if (levelNumber <= 80) return 6 + ((levelNumber - 31) * 3) ~/ 50;
    return min(12, 9 + (levelNumber - 81) ~/ 30);
  }

  /// Verilen numara için her zaman aynı çözülebilir seviyeyi üretir.
  Level generate(int levelNumber) {
    if (levelNumber < 1) {
      throw ArgumentError.value(levelNumber, 'levelNumber', 'En az 1 olmalı');
    }
    final colors = colorCountFor(levelNumber);
    final baseBalls = <ColorId>[
      for (var c = 0; c < colors; c++)
        for (var i = 0; i < _capacity; i++) c,
    ];

    for (var attempt = 0;; attempt++) {
      final seed = attempt == 0 ? levelNumber : levelNumber * 7919 + attempt;
      final rng = Random(seed);
      final balls = List<ColorId>.of(baseBalls)..shuffle(rng);
      final tubes = <List<ColorId>>[
        for (var t = 0; t < colors; t++)
          balls.sublist(t * _capacity, (t + 1) * _capacity),
        <ColorId>[],
        <ColorId>[],
      ];

      // Baştan tamamlanmış tüp varsa çok kolay / çözülmüş sayıp sonraki seed'e geç.
      if (_hasCompletedTube(tubes, _capacity)) continue;

      final level = Level(
        number: levelNumber,
        tubes: tubes,
        tubeCapacity: _capacity,
      );
      if (isSolvable(level)) return level;
    }
  }

  /// Seviyenin GameEngine kurallarıyla çözülebilir olduğunu doğrular.
  bool isSolvable(Level level, {int maxNodes = _defaultMaxNodes}) {
    final cap = level.tubeCapacity;
    if (cap <= 0 || maxNodes <= 0) return false;

    // Renkleri 1..K aralığına eşle ve toplam top sayılarını kontrol et.
    final colorMap = <ColorId, int>{};
    final counts = <int>[];
    var totalBalls = 0;
    var maxInitialLen = 0;

    for (final tube in level.tubes) {
      if (tube.length > maxInitialLen) maxInitialLen = tube.length;
      for (final c in tube) {
        final mapped = colorMap.putIfAbsent(c, () {
          counts.add(0);
          return counts.length;
        });
        counts[mapped - 1]++;
        totalBalls++;
      }
    }

    // Her rengin toplam adedi kapasitenin tam katı olmalı ve yeterli tüp bulunmalı.
    for (final count in counts) {
      if (count % cap != 0) return false;
    }
    if (totalBalls ~/ cap > level.tubes.length) return false;

    if (cap <= 7 && maxInitialLen <= 7 && counts.length <= 254) {
      return _solvePacked(level.tubes, colorMap, cap, maxNodes);
    }
    return _solveGeneric(level.tubes, colorMap, cap, maxNodes);
  }

  static bool _hasCompletedTube(List<List<ColorId>> tubes, int capacity) {
    for (final t in tubes) {
      if (t.length == capacity && t.every((c) => c == t.first)) return true;
    }
    return false;
  }

  /// Hızlı çözücü: her tüp 64-bit tamsayıya paketlenir (üst top en düşük baytta).
  static bool _solvePacked(
    List<List<ColorId>> rawTubes,
    Map<ColorId, int> colorMap,
    int cap,
    int maxNodes,
  ) {
    final n = rawTubes.length;
    final initialTubes = Int64List(n);
    for (var i = 0; i < n; i++) {
      var packed = 0;
      for (final c in rawTubes[i]) {
        packed = (packed << 8) | colorMap[c]!;
      }
      initialTubes[i] = packed;
    }
    _sortInt64(initialTubes);
    if (_isAllSolved(initialTubes, cap)) return true;

    var initialScore = 0;
    for (var i = 0; i < n; i++) {
      initialScore += _tubeScore(initialTubes[i], cap);
    }

    var nextId = 0;
    final start = _PackedState(initialTubes, initialScore, nextId);
    final visited = HashSet<_PackedState>()..add(start);
    final heap = _MaxHeap()..push(start);

    while (heap.isNotEmpty) {
      final cur = heap.pop();
      final curTubes = cur.tubes;

      for (var from = 0; from < n; from++) {
        final src = curTubes[from];
        if (src == 0) continue;
        if (from > 0 && src == curTubes[from - 1]) continue;

        final top = src & 0xFF;
        var topRun = 1;
        var rest = src >> 8;
        while ((rest & 0xFF) == top) {
          topRun++;
          rest >>= 8;
        }
        final srcMonochrome = rest == 0;
        // Tamamlanmış tüpten hamle yapma.
        if (srcMonochrome && topRun == cap) continue;

        var prevDst = -1;
        for (var to = 0; to < n; to++) {
          if (to == from) continue;
          final dst = curTubes[to];
          // İlk boş tüp (ve eşdeğer hedef tüpler) dışındakileri atla.
          if (dst == prevDst) continue;
          prevDst = dst;

          if (dst == 0) {
            // Tek renkli tüpü boş tüpe taşıma.
            if (srcMonochrome) continue;
          } else if ((dst & 0xFF) != top) {
            continue;
          }

          final dstLen = _tubeLength(dst);
          if (dstLen >= cap) continue;

          final free = cap - dstLen;
          final moveCount = topRun < free ? topRun : free;

          final newSrc = src >> (moveCount << 3);
          var newDst = dst;
          for (var k = 0; k < moveCount; k++) {
            newDst = (newDst << 8) | top;
          }

          final nextTubes = Int64List.fromList(curTubes);
          nextTubes[from] = newSrc;
          nextTubes[to] = newDst;
          _sortInt64(nextTubes);

          if (_isAllSolved(nextTubes, cap)) return true;

          final nextScore = cur.score -
              _tubeScore(src, cap) -
              _tubeScore(dst, cap) +
              _tubeScore(newSrc, cap) +
              _tubeScore(newDst, cap);
          final nextState = _PackedState(nextTubes, nextScore, ++nextId);
          if (visited.add(nextState)) {
            if (visited.length >= maxNodes) return false;
            heap.push(nextState);
          }
        }
      }
    }
    return false;
  }

  /// Genel yedek çözücü (büyük kapasite veya çok renkli özel test seviyeleri için).
  static bool _solveGeneric(
    List<List<ColorId>> rawTubes,
    Map<ColorId, int> colorMap,
    int cap,
    int maxNodes,
  ) {
    final n = rawTubes.length;
    final start = [
      for (final t in rawTubes) [for (final c in t) colorMap[c]!],
    ];
    bool isTubeDone(List<int> t) =>
        t.length == cap && t.every((c) => c == t.first);
    bool isSolved(List<List<int>> s) =>
        s.every((t) => t.isEmpty || isTubeDone(t));
    String canonicalKey(List<List<int>> s) {
      final parts = [for (final t in s) t.join(',')]..sort();
      return parts.join('|');
    }

    if (isSolved(start)) return true;
    final visited = HashSet<String>()..add(canonicalKey(start));
    final stack = <List<List<int>>>[start];

    while (stack.isNotEmpty) {
      final cur = stack.removeLast();
      for (var from = 0; from < n; from++) {
        final src = cur[from];
        if (src.isEmpty) continue;
        final top = src.last;
        var topRun = 1;
        while (topRun < src.length && src[src.length - 1 - topRun] == top) {
          topRun++;
        }
        final mono = topRun == src.length;
        if (mono && topRun == cap) continue;

        var usedEmptyForSrc = false;
        for (var to = 0; to < n; to++) {
          if (to == from) continue;
          final dst = cur[to];
          if (dst.length >= cap) continue;
          if (dst.isEmpty) {
            if (mono || usedEmptyForSrc) continue;
            usedEmptyForSrc = true;
          } else if (dst.last != top) {
            continue;
          }

          final free = cap - dst.length;
          final count = topRun < free ? topRun : free;
          final next = [for (final t in cur) List<int>.of(t)];
          next[to].addAll(next[from].sublist(next[from].length - count));
          next[from].removeRange(next[from].length - count, next[from].length);

          if (isSolved(next)) return true;
          if (visited.add(canonicalKey(next))) {
            if (visited.length >= maxNodes) return false;
            stack.add(next);
          }
        }
      }
    }
    return false;
  }

  static int _tubeLength(int t) {
    var len = 0;
    var cur = t;
    while (cur != 0) {
      len++;
      cur >>= 8;
    }
    return len;
  }

  static bool _isAllSolved(Int64List tubes, int cap) {
    for (var i = 0; i < tubes.length; i++) {
      final t = tubes[i];
      if (t == 0) continue;
      final top = t & 0xFF;
      var len = 1;
      var rest = t >> 8;
      while (rest != 0) {
        if ((rest & 0xFF) != top) return false;
        len++;
        rest >>= 8;
      }
      if (len != cap) return false;
    }
    return true;
  }

  /// Çözüme yakınlık puanı: tamamlanmış ve tek renkli tüpleri ödüllendirir, geçişleri cezalandırır.
  static int _tubeScore(int t, int cap) {
    if (t == 0) return 15;
    var prev = t & 0xFF;
    var len = 1;
    var transitions = 0;
    var samePairs = 0;
    var cur = t >> 8;
    while (cur != 0) {
      final b = cur & 0xFF;
      len++;
      if (b == prev) {
        samePairs++;
      } else {
        transitions++;
        prev = b;
      }
      cur >>= 8;
    }
    if (transitions == 0) {
      return len == cap ? 100 : len * len * 3;
    }
    return samePairs * 4 - transitions * 8;
  }

  static void _sortInt64(Int64List a) {
    for (var i = 1; i < a.length; i++) {
      final v = a[i];
      var j = i - 1;
      while (j >= 0 && a[j] > v) {
        a[j + 1] = a[j];
        j--;
      }
      a[j + 1] = v;
    }
  }
}

class _PackedState {
  _PackedState(this.tubes, this.score, this.id) : _hash = _computeHash(tubes);

  final Int64List tubes;
  final int score;
  final int id;
  final int _hash;

  static int _computeHash(Int64List tubes) {
    var h = 0x811c9dc5;
    for (var i = 0; i < tubes.length; i++) {
      final v = tubes[i];
      h = (h ^ v ^ (v >>> 32)) * 0x01000193;
    }
    return h & 0x7fffffff;
  }

  @override
  int get hashCode => _hash;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! _PackedState) return false;
    final a = tubes;
    final b = other.tubes;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _MaxHeap {
  final List<_PackedState> _items = [];

  bool get isNotEmpty => _items.isNotEmpty;

  void push(_PackedState state) {
    _items.add(state);
    var i = _items.length - 1;
    while (i > 0) {
      final p = (i - 1) >> 1;
      if (!_higher(state, _items[p])) break;
      _items[i] = _items[p];
      i = p;
    }
    _items[i] = state;
  }

  _PackedState pop() {
    final top = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      var i = 0;
      final n = _items.length;
      while (true) {
        final l = (i << 1) + 1;
        if (l >= n) break;
        final r = l + 1;
        final best = (r < n && _higher(_items[r], _items[l])) ? r : l;
        if (!_higher(_items[best], last)) break;
        _items[i] = _items[best];
        i = best;
      }
      _items[i] = last;
    }
    return top;
  }

  static bool _higher(_PackedState a, _PackedState b) =>
      a.score != b.score ? a.score > b.score : a.id > b.id;
}
