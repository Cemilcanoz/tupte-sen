// Sahibi: Serdar (Issue #2). Tüpleri çizer, dokunmayla seç-bırak, geri al, yeniden başlat.
// SÖZLEŞME: kazanınca Navigator.pop(context, true) döner. lib/levels/ import ETME — ilerlemeyi LevelSelectScreen kaydeder.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/ball_skin.dart';
import '../core/game_engine.dart';
import '../core/models.dart';
import '../core/sounds.dart';
import 'stuck_banner.dart';

class GameScreen extends StatefulWidget {
  const GameScreen(
      {super.key, required this.level, this.skin = const ColorSkin()});

  final Level level;
  final BallSkin skin;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameEngine _engine;
  int? _selected;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(widget.level);
  }

  void _restart() => setState(() {
        _engine = GameEngine(widget.level);
        _selected = null;
      });

  void _undo() => setState(() {
        if (_engine.undo()) Sounds.instance.play(GameSound.geriAl);
        _selected = null;
      });

  void _onTubeTap(int i) {
    if (_won) return;
    setState(() {
      final sel = _selected;
      if (sel == null) {
        if (_engine.tubes[i].isNotEmpty) {
          _selected = i;
          Sounds.instance.play(GameSound.secim);
        }
      } else if (sel == i) {
        _selected = null;
      } else if (_engine.move(sel, i)) {
        _selected = null;
        Sounds.instance.play(
          _engine.isTubeComplete(i) ? GameSound.tupTamam : GameSound.birak,
        );
      } else {
        // Geçersiz hamle: dokunulan tüp doluysa seçimi oraya al, değilse bırak.
        _selected = _engine.tubes[i].isNotEmpty ? i : null;
        Sounds.instance.play(GameSound.hata);
      }
    });
    if (_engine.isSolved) _onWin();
  }

  Future<void> _onWin() async {
    _won = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Tebrikler!'),
        content: Text(
            'Seviye ${widget.level.number} tamamlandı · ${_engine.history.length} hamle'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Devam'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Seviye ${widget.level.number}'),
        actions: [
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
                    _Tube(
                      key: ValueKey('tube-$i'),
                      balls: _engine.tubes[i],
                      capacity: _engine.capacity,
                      ballSize: ball,
                      skin: widget.skin,
                      selected: _selected == i,
                      complete: _engine.isTubeComplete(i),
                      onTap: () => _onTubeTap(i),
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
    required this.balls,
    required this.capacity,
    required this.ballSize,
    required this.skin,
    required this.selected,
    required this.complete,
    required this.onTap,
  });

  final List<ColorId> balls;
  final int capacity;
  final double ballSize;
  final BallSkin skin;
  final bool selected;
  final bool complete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const pad = 6.0;
    final lift = ballSize + 4;
    final border = complete
        ? scheme.primary
        : selected
            ? scheme.tertiary
            : AppTheme.tubeStroke(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Seçilince en üst top tüpün üstüne kalkar.
          SizedBox(height: lift),
          Container(
            width: ballSize + pad * 2,
            height: capacity * (ballSize + 4) + pad * 2,
            padding: const EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: AppTheme.tubeFill(context),
              border: Border.all(
                  color: border, width: selected || complete ? 3 : 2),
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(4),
                bottom: Radius.circular(ballSize / 2 + pad),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var j = 0; j < balls.length; j++)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 150),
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
        ],
      ),
    );
  }
}
