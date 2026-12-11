// Sahibi: Serdar (Issue #2). Tüpleri çizer, dokunmayla seç-bırak, geri al, yeniden başlat.
// SÖZLEŞME: her çözüşte [onSolved] çağrılır (ilerleme kaydı için; Tekrar oyna sonrası yine); "Sonraki seviye" → Navigator.pop(context, true).
// lib/levels/ import ETME — ilerlemeyi LevelSelectScreen kaydeder.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/ball_skin.dart';
import '../core/game_engine.dart';
import '../core/haptics.dart';
import '../core/models.dart';
import '../core/sounds.dart';
import 'ball_flight.dart';
import 'glass_tube.dart';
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
  final _boardStackKey = GlobalKey();
  final _tubeKeys = <int, GlobalKey>{};
  _FlightInfo? _flight;
  int _flightId = 0;
  double _ballSize = 40;

  GlobalKey _tubeKey(int i) => _tubeKeys.putIfAbsent(i, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(widget.level);
  }

  void _restart() => setState(() {
        _flight = null;
        _engine = GameEngine(widget.level);
        _selected = null;
        _won = false;
        _hints = kHintsPerLevel;
        _hint = null;
      });

  void _undo() => setState(() {
        _flight = null;
        if (_engine.undo()) Sounds.instance.play(GameSound.geriAl);
        _selected = null;
        _hint = null;
      });

  void _onHint() {
    if (_won || _hints <= 0) return;
    final hadFlight = _flight != null;
    final move = findHint(
      _engine.tubes,
      _engine.capacity,
      lastMove: _engine.history.lastOrNull,
    );
    if (move == null) {
      if (hadFlight) setState(() => _flight = null);
      return;
    }
    setState(() {
      _flight = null;
      _hint = move;
      _hints--;
    });
  }

  void _onTubeTap(int i) {
    if (_won || _flight != null) return;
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
        _flight = _FlightInfo.tryCreate(
          id: ++_flightId,
          stackKey: _boardStackKey,
          fromTubeKey: _tubeKey(sel),
          toTubeKey: _tubeKey(i),
          toTube: i,
          color: _engine.tubes[i].last,
          toSlot: _engine.tubes[i].length - 1,
          toComplete: _engine.isTubeComplete(i),
          capacity: _engine.capacity,
          ballSize: _ballSize,
        );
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
    final look = TubeLook.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: look.background),
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: look.ink,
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
          // Topları olabildiğince büyük çiz: 1–4 sıra dene, en büyük topu veren dizilimi seç.
          const gap = 12.0;
          var ball = 0.0;
          var perRow = n;
          for (var rows = 1; rows <= math.min(4, n); rows++) {
            final per = (n / rows).ceil();
            final byWidth = (c.maxWidth - 32) / per - gap - 12;
            final byHeight =
                (c.maxHeight - 32) / rows / (_engine.capacity + 2.2);
            final size = math.min(byWidth, byHeight).clamp(18.0, 72.0);
            // Eşitlikte az sıra kalsın; sıralar dengeli dolsun (5 tüp → 3 + 2).
            if (size > ball + 0.5) {
              ball = size;
              perRow = per;
            }
          }
          // Tüp kutusu en az 48 px (dokunma hedefi); satır genişliği tam perRow tüp alır.
          final slot = math.max(48.0, ball + 12);
          final rowWidth = perRow * slot + (perRow - 1) * gap + 1;
          _ballSize = ball;
          final board = Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: rowWidth,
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
                        tubeKey: _tubeKey(i),
                        index: i,
                        balls: _engine.tubes[i],
                        capacity: _engine.capacity,
                        ballSize: ball,
                        skin: widget.skin,
                        selected: _selected == i,
                        complete: _engine.isTubeComplete(i),
                        hideTopBall: _flight?.toTube == i,
                        onTap: () => _onTubeTap(i),
                      ),
                    ),
                ],
              ),
              ),
            ),
          );
          return _BoardFlightStack(
            stackKey: _boardStackKey,
            flight: _flight,
            skin: widget.skin,
            onFlightDone: (id) {
              if (_flight?.id == id) setState(() => _flight = null);
            },
            child: board,
          );
        }),
      ),
    ),
    );
  }
}

class _Tube extends StatelessWidget {
  const _Tube({
    super.key,
    this.tubeKey,
    required this.index,
    required this.balls,
    required this.capacity,
    required this.ballSize,
    required this.skin,
    required this.selected,
    required this.complete,
    this.hideTopBall = false,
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

  final GlobalKey? tubeKey;
  final int index;
  final List<ColorId> balls;
  final int capacity;
  final double ballSize;
  final BallSkin skin;
  final bool selected;
  final bool complete;
  final bool hideTopBall;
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
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    const pad = 6.0;
    final lift = ballSize + 4;
    final look = TubeLook.of(context);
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
            key: tubeKey,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Seçilince en üst top tüpün üstüne kalkar.
                SizedBox(height: lift),
                ExcludeSemantics(
                  child: CustomPaint(
                    // Cam tüp (glass_tube.dart): arka cam topların arkasında, yansımalar önünde.
                    painter: GlassTubeBackPainter(look),
                    foregroundPainter: GlassTubeFrontPainter(
                      look: look,
                      selected: selected,
                      complete: complete,
                    ),
                    child: Container(
                    width: ballSize + pad * 2,
                    height: capacity * (ballSize + 4) + pad * 2,
                    padding: const EdgeInsets.all(pad),
                    // Şeffaf kenar: top konumları _FlightInfo hesabıyla aynı kalsın (2/3 px).
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: Colors.transparent,
                          width: selected || complete ? 3 : 2),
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
                            child: Opacity(
                              opacity:
                                  hideTopBall && j == balls.length - 1 ? 0 : 1,
                              child: SizedBox(
                                width: ballSize,
                                height: ballSize,
                                child: skin.buildBall(balls[j], ballSize),
                              ),
                            ),
                          ),
                      ],
                    ),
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

/// Aktif top uçuşunun görsel verisi ve tüp içi konum hesabı (#55).
class _FlightInfo {
  const _FlightInfo({
    required this.id,
    required this.toTube,
    required this.color,
    required this.ballSize,
    required this.from,
    required this.to,
  });

  final int id;
  final int toTube;
  final ColorId color;
  final double ballSize;
  final Offset from;
  final Offset to;

  /// Tüp GlobalKey'lerinden Stack yerel koordinatlarında başlangıç ve varış noktalarını hesaplar.
  static _FlightInfo? tryCreate({
    required int id,
    required GlobalKey stackKey,
    required GlobalKey fromTubeKey,
    required GlobalKey toTubeKey,
    required int toTube,
    required ColorId color,
    required int toSlot,
    required bool toComplete,
    required int capacity,
    required double ballSize,
  }) {
    final stackBox = stackKey.currentContext?.findRenderObject() as RenderBox?;
    final fromBox =
        fromTubeKey.currentContext?.findRenderObject() as RenderBox?;
    final toBox = toTubeKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null ||
        fromBox == null ||
        toBox == null ||
        !stackBox.hasSize ||
        !fromBox.hasSize ||
        !toBox.hasSize) {
      return null;
    }

    final fromLocal = _ballOffsetInTube(
      tubeSize: fromBox.size,
      slot: 0,
      capacity: capacity,
      ballSize: ballSize,
      lifted: true,
      thickBorder: true,
    );
    final toLocal = _ballOffsetInTube(
      tubeSize: toBox.size,
      slot: toSlot,
      capacity: capacity,
      ballSize: ballSize,
      lifted: false,
      thickBorder: toComplete,
    );

    return _FlightInfo(
      id: id,
      toTube: toTube,
      color: color,
      ballSize: ballSize,
      from: stackBox.globalToLocal(fromBox.localToGlobal(fromLocal)),
      to: stackBox.globalToLocal(toBox.localToGlobal(toLocal)),
    );
  }

  /// `_Tube` yerleşimiyle bire bir tutarlı sol-üst top konumu.
  static Offset _ballOffsetInTube({
    required Size tubeSize,
    required int slot,
    required int capacity,
    required double ballSize,
    required bool lifted,
    required bool thickBorder,
  }) {
    const pad = 6.0;
    final borderWidth = thickBorder ? 3.0 : 2.0;
    final lift = ballSize + 4;
    final containerWidth = ballSize + pad * 2;
    final containerHeight = capacity * (ballSize + 4) + pad * 2;
    final containerLeft = (tubeSize.width - containerWidth) / 2;
    final bottom =
        lifted ? capacity * (ballSize + 4) + pad : slot * (ballSize + 4);
    final dx = containerLeft + pad + borderWidth;
    final dy =
        lift + containerHeight - pad - borderWidth - bottom - ballSize;
    return Offset(dx, dy);
  }
}

/// Tahtayı saran Stack ve aktif `BallFlight` katmanı (#55).
class _BoardFlightStack extends StatelessWidget {
  const _BoardFlightStack({
    required this.stackKey,
    required this.flight,
    required this.skin,
    required this.onFlightDone,
    required this.child,
  });

  final GlobalKey stackKey;
  final _FlightInfo? flight;
  final BallSkin skin;
  final ValueChanged<int> onFlightDone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = flight;
    return Stack(
      key: stackKey,
      clipBehavior: Clip.none,
      children: [
        child,
        if (f != null)
          BallFlight(
            key: ValueKey('ball-flight-${f.id}'),
            from: f.from,
            to: f.to,
            onDone: () => onFlightDone(f.id),
            child: SizedBox(
              width: f.ballSize,
              height: f.ballSize,
              child: skin.buildBall(f.color, f.ballSize),
            ),
          ),
      ],
    );
  }
}
