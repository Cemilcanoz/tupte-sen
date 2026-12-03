// Sahibi: Serdar (Issue #2). Tüpleri çizer, dokunmayla seç-bırak, geri al, yeniden başlat.
// SÖZLEŞME: her çözüşte [onSolved] çağrılır (ilerleme kaydı için; Tekrar oyna sonrası yine); "Sonraki seviye" → Navigator.pop(context, true).
// lib/levels/ import ETME — ilerlemeyi LevelSelectScreen kaydeder.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/ball_skin.dart';
import '../core/game_engine.dart';
import '../core/haptics.dart';
import '../core/models.dart';
import '../core/sounds.dart';
import 'hint.dart';
import 'score.dart';
import 'stuck_banner.dart';
import 'win_overlay.dart';

class GameScreen extends StatefulWidget {
  const GameScreen(
      {super.key, required this.level, this.skin = const ColorSkin(), this.onSolved});

  final Level level;
  final BallSkin skin;

  /// Seviye her çözüldüğünde çağrılır (#40). Oyuncu kazanma ekranından geri tuşuyla
  /// çıksa bile ilerleme kaydedilsin diye pop'u beklemez.
  final VoidCallback? onSolved;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameEngine _engine;
  int? _selected;
  bool _won = false;
  bool _closing = false;
  int _hints = kHintsPerLevel;
  Move? _hint;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(widget.level);
  }

  void _restart() => setState(() {
        _engine = GameEngine(widget.level);
        _selected = null;
        _won = false;
        _hints = kHintsPerLevel;
        _hint = null;
      });

  void _undo() => setState(() {
        if (_engine.undo()) Sounds.instance.play(GameSound.geriAl);
        _selected = null;
        _hint = null;
      });

  void _onHint() {
    if (_won || _hints <= 0) return;
    final move = findHint(
      _engine.tubes,
      _engine.capacity,
      lastMove: _engine.history.lastOrNull,
    );
    if (move == null) return;
    setState(() {
      _hint = move;
      _hints--;
    });
  }

  void _onTubeTap(int i) {
    if (_won) return;
    setState(() {
      final sel = _selected;
      if (sel == null) {
        if (_engine.tubes[i].isNotEmpty) {
          _selected = i;
          Sounds.instance.play(GameSound.secim);
          Haptics.instance.select();
        }
      } else if (sel == i) {
        _selected = null;
      } else if (_engine.move(sel, i)) {
        _selected = null;
        _hint = null;
        Sounds.instance.play(
          _engine.isTubeComplete(i) ? GameSound.tupTamam : GameSound.birak,
        );
      } else {
        // Geçersiz hamle: dokunulan tüp doluysa seçimi oraya al, değilse bırak.
        _selected = _engine.tubes[i].isNotEmpty ? i : null;
        Sounds.instance.play(GameSound.hata);
        Haptics.instance.error();
      }
    });
    if (_engine.isSolved) _onWin();
  }

  void _onWin() {
    // Kazanma sesi WinOverlay'de (#13) çalar.
    setState(() => _won = true);
    Haptics.instance.win();
    widget.onSolved?.call();
  }

  /// "Sonraki seviye": çift dokunuşta ikinci pop seviye ekranını kapatmasın.
  void _next() {
    if (_closing || !mounted) return;
    _closing = true;
    Navigator.pop(context, true);
  }

  bool _exitDialogOpen = false;

  /// Hamle yapılmış ve kazanılmamışsa çıkış onayı sorar (#39).
  Future<void> _confirmExit() async {
    if (_closing || _exitDialogOpen || !mounted) return;
    _exitDialogOpen = true;
    bool? shouldExit;
    try {
      shouldExit = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Seviyeden çıkılsın mı?'),
          content: const Text('İlerlemen kaydedilmez.'),
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Çık'),
            ),
          ],
        ),
      );
    } finally {
      _exitDialogOpen = false;
    }
    if (shouldExit != true || !mounted || _closing) return;
    _closing = true;
    Navigator.pop(context, false);
  }

  int get _stars => starsFor(math.max(1, _engine.history.length), widget.level.colorCount);

  @override
  Widget build(BuildContext context) {
    // #39: hamle yapılmışsa geri tuşu onay sorar; kazanınca ya da hamle yokken doğrudan çıkar.
    return PopScope(
      canPop: _closing || _won || _engine.history.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Stack(
        children: [
          _board(context),
          // #13 + #40: kazanınca yıldızlı katman.
          if (_won)
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: WinOverlay(
                  stars: _stars,
                  moves: _engine.history.length,
                  onNext: _next,
                  onReplay: () {
                    if (!_closing) _restart();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _board(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Seviye ${widget.level.number}'),
        actions: [
          HintButton(
            remaining: _hints,
            onPressed: _won || _hints == 0 ? null : _onHint,
          ),
          IconButton(
            tooltip: 'Geri al',
            icon: const Icon(Icons.undo),
            onPressed: _engine.history.isEmpty || _won ? null : _undo,
          ),
          IconButton(
            tooltip: 'Yeniden başlat',
            icon: const Icon(Icons.refresh),
            onPressed: _won ? null : _restart,
          ),
        ],
      ),
      // #36: hamle kalmayınca uyarı şeridi.
      bottomNavigationBar: StuckBanner(
        visible: !_won && !_engine.hasAnyMove,
        onUndo: _engine.history.isEmpty ? null : _undo,
        onRestart: _restart,
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final n = _engine.tubes.length;
          final rows = n <= 6 ? 1 : (n / 7).ceil().clamp(2, 3);
          final perRow = (n / rows).ceil();
          const gap = 12.0;
          final byWidth = (c.maxWidth - 32) / perRow - gap - 12;
          final byHeight = (c.maxHeight - 32) / rows / (_engine.capacity + 1.6);
          final ball = math.min(byWidth, byHeight).clamp(18.0, 56.0);
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: gap,
                runSpacing: ball,
                children: [
                  for (var i = 0; i < n; i++)
                    HintHighlight.forTube(
                      tubeIndex: i,
                      move: _hint,
                      child: _Tube(
                        key: ValueKey('tube-$i'),
                        index: i,
                        balls: _engine.tubes[i],
                        capacity: _engine.capacity,
                        ballSize: ball,
                        skin: widget.skin,
                        selected: _selected == i,
                        complete: _engine.isTubeComplete(i),
                        onTap: () => _onTubeTap(i),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _Tube extends StatelessWidget {
  const _Tube({
    super.key,
    required this.index,
    required this.balls,
    required this.capacity,
    required this.ballSize,
    required this.skin,
    required this.selected,
    required this.complete,
    required this.onTap,
  });

  static const _colorNames = <String>[
    'kırmızı',
    'mavi',
    'yeşil',
    'sarı',
    'mor',
    'turuncu',
    'camgöbeği',
    'pembe',
    'kahverengi',
    'gri',
    'açık yeşil',
    'lacivert',
  ];

  final int index;
  final List<ColorId> balls;
  final int capacity;
  final double ballSize;
  final BallSkin skin;
  final bool selected;
  final bool complete;
  final VoidCallback onTap;

  String _semanticLabel() {
    final number = index + 1;
    final parts = <String>['$number. tüp'];
    if (balls.isEmpty) {
      parts.add('boş');
    } else {
      final topColor = _colorNames[balls.last % _colorNames.length];
      parts.add('${balls.length} top');
      parts.add('en üst $topColor');
    }
    if (selected) parts.add('seçili');
    if (complete) parts.add('tamamlandı');
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    const pad = 6.0;
    final lift = ballSize + 4;
    final border = complete
        ? scheme.primary
        : selected
            ? scheme.tertiary
            : AppTheme.tubeStroke(context);
    final bottomRadius = Radius.circular(ballSize / 2 + pad);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: _semanticLabel(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.vertical(
            top: const Radius.circular(8),
            bottom: bottomRadius,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Seçilince en üst top tüpün üstüne kalkar.
                SizedBox(height: lift),
                ExcludeSemantics(
                  child: Container(
                    width: ballSize + pad * 2,
                    height: capacity * (ballSize + 4) + pad * 2,
                    padding: const EdgeInsets.all(pad),
                    decoration: BoxDecoration(
                      color: AppTheme.tubeFill(context),
                      border: Border.all(
                          color: border, width: selected || complete ? 3 : 2),
                      borderRadius: BorderRadius.vertical(
                        top: const Radius.circular(4),
                        bottom: bottomRadius,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var j = 0; j < balls.length; j++)
                          AnimatedPositioned(
                            duration: disableAnimations
                                ? Duration.zero
                                : const Duration(milliseconds: 150),
                            curve: Curves.easeOut,
                            left: 0,
                            bottom: selected && j == balls.length - 1
                                ? capacity * (ballSize + 4) + pad
                                : j * (ballSize + 4),
                            child: SizedBox(
                              width: ballSize,
                              height: ballSize,
                              child: skin.buildBall(balls[j], ballSize),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
