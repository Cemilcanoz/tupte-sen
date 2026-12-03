// Issue #37: İpucu mantığı, düğmesi ve tüp vurgusu (#40 entegrasyonu için hazır).
// #40 GameScreen bağlantısı: State'te `int _hints = kHintsPerLevel;` ve `Move? _hint;` tut; hamle/geri almada `_hint = null`, yeniden başlatmada ikisini sıfırla.
// AppBar actions'a `HintButton(remaining: _hints, onPressed: _won ? null : _onHint)` koy; `_onHint`'te `findHint(_engine.tubes, _engine.capacity, lastMove: _engine.history.lastOrNull)` dönen hamleyi `_hint`'e ata ve `_hints--` yap.
// Tüp çiziminde `_Tube` widget'ını `HintHighlight.forTube(tubeIndex: i, move: _hint, child: _Tube(...))` ile sar.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/models.dart';
import '../levels/level_generator.dart';

/// Seviye başına başlangıç ipucu hakkı.
const int kHintsPerLevel = 3;

/// İpucu aramasında aday başına varsayılan en yüksek düğüm sınırı.
const int kHintDefaultMaxNodes = 6000;

const int _kFastPassMaxNodes = 1500;
const int _kTotalDeepBudget = 48000;

/// Mevcut tüp durumundan çözülebilir bir sonraki iyi hamleyi (gerçek tüp indeksleriyle) döndürür.
/// Çözülmüş durumda veya çözülebilir hiçbir hamle kalmadığında `null` döner.
Move? findHint(
  List<List<ColorId>> tubes,
  int capacity, {
  Move? lastMove,
  int maxNodes = kHintDefaultMaxNodes,
}) {
  if (capacity <= 0 || maxNodes <= 0 || tubes.isEmpty) return null;
  if (_isAllSolved(tubes, capacity)) return null;

  final n = tubes.length;
  final candidates = <_ScoredMove>[];

  for (var from = 0; from < n; from++) {
    final src = tubes[from];
    if (src.isEmpty) continue;

    final top = src.last;
    var topRun = 1;
    while (topRun < src.length && src[src.length - 1 - topRun] == top) {
      topRun++;
    }
    final srcMonochrome = topRun == src.length;

    // Tamamlanmış tüpten hamle üretme.
    if (srcMonochrome && src.length == capacity) continue;

    var sawNonReverseEmpty = false;
    for (var to = 0; to < n; to++) {
      if (to == from) continue;
      final dst = tubes[to];
      if (dst.length >= capacity) continue;

      final isReverse =
          lastMove != null && from == lastMove.to && to == lastMove.from;

      if (dst.isEmpty) {
        // Tek renkli tüpü boş tüpe taşımak durumu değiştirmez.
        if (srcMonochrome) continue;
        if (sawNonReverseEmpty) continue;
        if (!isReverse) sawNonReverseEmpty = true;
      } else if (dst.last != top) {
        continue;
      }

      final free = capacity - dst.length;
      final count = math.min(topRun, free);
      final score = _scoreMove(
        tubes: tubes,
        capacity: capacity,
        from: from,
        to: to,
        top: top,
        topRun: topRun,
        srcMonochrome: srcMonochrome,
        count: count,
        isReverse: isReverse,
      );
      candidates.add(_ScoredMove(Move(from, to, count), score));
    }
  }

  if (candidates.isEmpty) return null;
  candidates.sort();

  // Eşdeğer sonuç durumlarını tekilleştirerek gereksiz çözücü çağrılarını önle.
  final seenStates = <String>{};
  final uniqueCandidates = <({Move move, Level level})>[];
  for (final c in candidates) {
    final nextTubes = _applyMove(tubes, c.move);
    if (seenStates.add(_canonicalKey(nextTubes))) {
      uniqueCandidates.add((
        move: c.move,
        level: Level(number: 1, tubes: nextTubes, tubeCapacity: capacity),
      ));
    }
  }

  final generator = LevelGenerator();
  final fastLimit = math.min(_kFastPassMaxNodes, maxNodes);

  // İlk geçiş: dar düğüm sınırıyla hızlıca çözülebilen en yüksek puanlı hamleyi bul.
  for (final item in uniqueCandidates) {
    if (generator.isSolvable(item.level, maxNodes: fastLimit)) {
      return item.move;
    }
  }

  if (maxNodes <= fastLimit) return null;

  // İkinci geçiş: zor durumlar için toplam bütçeyi aşmadan daha derin ara.
  final deepLimit = math.min(
    maxNodes,
    math.max(fastLimit + 1, _kTotalDeepBudget ~/ uniqueCandidates.length),
  );
  for (final item in uniqueCandidates) {
    if (generator.isSolvable(item.level, maxNodes: deepLimit)) {
      return item.move;
    }
  }

  return null;
}

bool _isTubeComplete(List<ColorId> tube, int capacity) =>
    tube.length == capacity && tube.every((c) => c == tube.first);

bool _isAllSolved(List<List<ColorId>> tubes, int capacity) =>
    tubes.every((t) => t.isEmpty || _isTubeComplete(t, capacity));

int _scoreMove({
  required List<List<ColorId>> tubes,
  required int capacity,
  required int from,
  required int to,
  required ColorId top,
  required int topRun,
  required bool srcMonochrome,
  required int count,
  required bool isReverse,
}) {
  final src = tubes[from];
  final dst = tubes[to];
  final dstMonochrome = dst.every((c) => c == top);
  final newDstLen = dst.length + count;
  final completesDst = dstMonochrome && newDstLen == capacity;

  int score;
  if (completesDst) {
    // 1. öncelik: tüp tamamlayan hamle.
    score = 3000;
    if (_solvesAllAfterMove(tubes, capacity, from, to, count)) {
      score += 400;
    }
    if (count == topRun) score += 80;
    if (src.length == count) score += 50;
    score += math.min(dst.length, 10) * 10;
  } else if (dst.isNotEmpty) {
    // 2. öncelik: aynı renge bırakan hamle.
    score = 2000;
    if (dstMonochrome) score += 250;
    if (!srcMonochrome) score += 150;
    if (count == topRun) score += 100;
    if (src.length == count) score += 60;
    score += math.min(newDstLen, 10) * 10 + math.min(count, 10) * 3;
  } else {
    // 3. öncelik: boş tüpe açan hamle.
    score = 1000;
    if (count == topRun) score += 80;
    if (src.length > count) {
      final uncovered = src[src.length - 1 - count];
      if (_hasMatchingTopElsewhere(tubes, capacity, from, uncovered)) {
        score += 120;
      }
    }
    score += math.min(count, 10) * 15;
  }

  // Geri dönüş hamlesini en sona bırak.
  if (isReverse) {
    score -= 5000;
  }
  return score;
}

bool _solvesAllAfterMove(
  List<List<ColorId>> tubes,
  int capacity,
  int from,
  int to,
  int count,
) {
  for (var i = 0; i < tubes.length; i++) {
    if (i == to) continue; // Çağıran yerde hedef tüp zaten tamamlanıyor.
    if (i == from) {
      final remLen = tubes[from].length - count;
      if (remLen == 0) continue;
      if (remLen != capacity) return false;
      final first = tubes[from].first;
      for (var j = 1; j < remLen; j++) {
        if (tubes[from][j] != first) return false;
      }
      continue;
    }
    final t = tubes[i];
    if (t.isNotEmpty && !_isTubeComplete(t, capacity)) return false;
  }
  return true;
}

bool _hasMatchingTopElsewhere(
  List<List<ColorId>> tubes,
  int capacity,
  int excludedTube,
  ColorId color,
) {
  for (var i = 0; i < tubes.length; i++) {
    if (i == excludedTube) continue;
    final t = tubes[i];
    if (t.isEmpty || _isTubeComplete(t, capacity)) continue;
    if (t.last == color) return true;
  }
  return false;
}

List<List<ColorId>> _applyMove(List<List<ColorId>> tubes, Move m) {
  final moved = tubes[m.from].sublist(tubes[m.from].length - m.count);
  return [
    for (var i = 0; i < tubes.length; i++)
      if (i == m.from)
        tubes[i].sublist(0, tubes[i].length - m.count)
      else if (i == m.to)
        <ColorId>[...tubes[i], ...moved]
      else
        List<ColorId>.of(tubes[i]),
  ];
}

String _canonicalKey(List<List<ColorId>> tubes) {
  final parts = [for (final t in tubes) t.join(',')]..sort();
  return parts.join('|');
}

class _ScoredMove implements Comparable<_ScoredMove> {
  const _ScoredMove(this.move, this.score);

  final Move move;
  final int score;

  @override
  int compareTo(_ScoredMove other) {
    if (score != other.score) return other.score.compareTo(score);
    if (move.from != other.move.from) {
      return move.from.compareTo(other.move.from);
    }
    return move.to.compareTo(other.move.to);
  }
}

/// Ampul ikonu ve kalan hak rozeti gösteren ipucu düğmesi.
class HintButton extends StatelessWidget {
  const HintButton({
    super.key,
    required this.remaining,
    required this.onPressed,
  });

  final int remaining;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final effectiveOnPressed = remaining > 0 ? onPressed : null;
    final enabled = effectiveOnPressed != null;
    final displayCount = remaining < 0 ? 0 : remaining;

    return IconButton(
      tooltip: 'İpucu',
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: effectiveOnPressed,
      icon: Badge(
        backgroundColor:
            enabled ? scheme.tertiaryContainer : scheme.surfaceContainerHighest,
        textColor: enabled
            ? scheme.onTertiaryContainer
            : scheme.onSurface.withValues(alpha: 0.38),
        textStyle: theme.textTheme.labelSmall,
        label: Text('$displayCount'),
        child: const Icon(Icons.lightbulb_outline),
      ),
    );
  }
}

/// Önerilen hamledeki tüpleri 1 saniye boyunca `colorScheme.tertiary` çerçeveyle vurgular.
class HintHighlight extends StatefulWidget {
  const HintHighlight({
    super.key,
    required this.active,
    required this.child,
    this.pulseToken,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.onCompleted,
  });

  /// Verilen [tubeIndex] önerilen [move]'un kaynak veya hedef tüpüyse vurguyu başlatır.
  HintHighlight.forTube({
    super.key,
    required int tubeIndex,
    required Move? move,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.onCompleted,
  })  : active = isTubeInMove(tubeIndex, move),
        pulseToken = move;

  /// Toplam vurgu süresi (4 × 250 ms = 1 sn).
  static const Duration totalDuration = Duration(seconds: 1);

  /// Tek yarım nabız animasyon süresi (150–350 ms kuralına uygun).
  static const Duration pulseDuration = Duration(milliseconds: 250);

  static const int _totalHalfPulses = 4;

  /// [tubeIndex] tüpü [move] hamlesinin kaynağı ya da hedefi mi.
  static bool isTubeInMove(int tubeIndex, Move? move) =>
      move != null && (move.from == tubeIndex || move.to == tubeIndex);

  final bool active;
  final Widget child;
  final Object? pulseToken;
  final BorderRadiusGeometry borderRadius;
  final VoidCallback? onCompleted;

  @override
  State<HintHighlight> createState() => _HintHighlightState();
}

class _HintHighlightState extends State<HintHighlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  Timer? _staticTimer;
  int _completedHalfPulses = 0;
  bool _highlighting = false;
  bool _reduceMotion = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: HintHighlight.pulseDuration,
    )..addStatusListener(_onAnimationStatus);
    _curved = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    final previousReduce = _reduceMotion;
    _reduceMotion = reduce;

    if (!_initialized) {
      _initialized = true;
      if (widget.active) {
        _startHighlight();
      }
    } else if (_highlighting && reduce && !previousReduce) {
      _startHighlight();
    }
  }

  @override
  void didUpdateWidget(covariant HintHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) {
      if (_highlighting) {
        setState(_stopInternal);
      }
      return;
    }
    final retriggered = !oldWidget.active ||
        (widget.pulseToken != null &&
            !identical(oldWidget.pulseToken, widget.pulseToken));
    if (retriggered) {
      setState(_startHighlight);
    }
  }

  void _startHighlight() {
    _stopInternal();
    _highlighting = true;
    if (_reduceMotion) {
      _staticTimer = Timer(HintHighlight.totalDuration, () {
        if (!mounted) return;
        setState(() => _highlighting = false);
        widget.onCompleted?.call();
      });
    } else {
      _controller.forward();
    }
  }

  void _stopInternal() {
    _highlighting = false;
    _staticTimer?.cancel();
    _staticTimer = null;
    _controller.stop();
    _controller.reset();
    _completedHalfPulses = 0;
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (!_highlighting) return;
    if (status == AnimationStatus.completed) {
      _completedHalfPulses++;
      _controller.reverse();
    } else if (status == AnimationStatus.dismissed) {
      _completedHalfPulses++;
      if (_completedHalfPulses < HintHighlight._totalHalfPulses) {
        _controller.forward();
      } else {
        setState(() => _highlighting = false);
        widget.onCompleted?.call();
      }
    }
  }

  @override
  void dispose() {
    _stopInternal();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tertiary = Theme.of(context).colorScheme.tertiary;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (_highlighting)
          Positioned.fill(
            child: IgnorePointer(
              child: _reduceMotion
                  ? DecoratedBox(
                      key: const ValueKey('hint-highlight-frame'),
                      decoration: BoxDecoration(
                        borderRadius: widget.borderRadius,
                        border: Border.all(color: tertiary, width: 3),
                      ),
                    )
                  : AnimatedBuilder(
                      animation: _curved,
                      builder: (context, _) {
                        final alpha = 0.25 + 0.75 * _curved.value;
                        return DecoratedBox(
                          key: const ValueKey('hint-highlight-frame'),
                          decoration: BoxDecoration(
                            color: tertiary.withValues(
                                alpha: 0.08 * _curved.value),
                            borderRadius: widget.borderRadius,
                            border: Border.all(
                              color: tertiary.withValues(alpha: alpha),
                              width: 3,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
      ],
    );
  }
}
