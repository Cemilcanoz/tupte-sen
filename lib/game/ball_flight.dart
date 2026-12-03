// Issue #14: Tüpler arası top uçuş animasyonu (GameScreen bağlantısı #40'ta yapılacak).
// Bağlantı (#40): Tahtayı saran Stack (veya OverlayEntry içindeki Stack) koordinatlarında kaynak ve
// hedef topun sol-üst noktalarını RenderBox.localToGlobal / globalToLocal ile hesapla; Stack'e
// `BallFlight(from: ..., to: ..., child: skin.buildBall(id, ballSize), onDone: ...)` ekle ve onDone'da kaldır.
import 'dart:math' as math;

import 'package:flutter/material.dart';

const Duration _defaultFlightDuration = Duration(milliseconds: 280);
const double _liftEndT = 0.15;
const double _arcEndT = 0.85;
const double _bounceHeight = 6.0;

/// Kaynak [from] noktasından hedef [to] noktasına [t] (0..1) anındaki uçuş konumu.
///
/// Önce kaynaktan dikey kalkar, ardından mesafeye göre yükselen ikinci dereceden
/// Bezier yayı çizer, son %15'te hafif sekme ile [to] noktasına yerleşir.
Offset flightPoint(Offset from, Offset to, double t) {
  if (t.isNaN || t <= 0.0) return from;
  if (t >= 1.0) return to;

  final distance = (to - from).distance;
  final liftHeight = (16.0 + distance * 0.08).clamp(16.0, 36.0);
  final liftTop = Offset(from.dx, from.dy - liftHeight);

  if (t <= _liftEndT) {
    final u = Curves.easeOut.transform(t / _liftEndT);
    return Offset.lerp(from, liftTop, u)!;
  }

  if (t <= _arcEndT) {
    final u = (t - _liftEndT) / (_arcEndT - _liftEndT);
    final arcHeight = (24.0 + distance * 0.22).clamp(24.0, 160.0);
    final highestY = math.min(liftTop.dy, to.dy);
    final apexY = highestY - arcHeight;
    final control = Offset(
      (liftTop.dx + to.dx) / 2,
      2 * apexY - 0.5 * (liftTop.dy + to.dy),
    );
    final oneMinusU = 1.0 - u;
    return Offset(
      oneMinusU * oneMinusU * liftTop.dx +
          2 * oneMinusU * u * control.dx +
          u * u * to.dx,
      oneMinusU * oneMinusU * liftTop.dy +
          2 * oneMinusU * u * control.dy +
          u * u * to.dy,
    );
  }

  final v = (t - _arcEndT) / (1.0 - _arcEndT);
  final bounceOffset = _bounceHeight * math.sin(math.pi * v);
  return Offset(to.dx, to.dy - bounceOffset);
}

/// Bir `Stack` içinde [from] konumundan [to] konumuna uçan top bileşeni.
class BallFlight extends StatefulWidget {
  const BallFlight({
    super.key,
    required this.from,
    required this.to,
    required this.child,
    required this.onDone,
    this.duration = _defaultFlightDuration,
  });

  final Offset from;
  final Offset to;
  final Widget child;
  final VoidCallback onDone;
  final Duration duration;

  @override
  State<BallFlight> createState() => _BallFlightState();
}

class _BallFlightState extends State<BallFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;
  bool _postFrameScheduled = false;
  bool _doneCalled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _notifyDoneOnce();
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_doneCalled) return;
    if (_shouldSkipAnimation(context)) {
      _controller.stop();
      _schedulePostFrameDone();
    } else if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(BallFlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }
  }

  bool _shouldSkipAnimation(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      widget.duration <= Duration.zero;

  void _schedulePostFrameDone() {
    if (_postFrameScheduled) return;
    _postFrameScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyDoneOnce();
    });
  }

  void _notifyDoneOnce() {
    if (!mounted || _doneCalled) return;
    _doneCalled = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_shouldSkipAnimation(context)) {
      return Positioned(
        left: widget.to.dx,
        top: widget.to.dy,
        child: IgnorePointer(child: widget.child),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      child: IgnorePointer(child: widget.child),
      builder: (context, child) {
        final pos = flightPoint(widget.from, widget.to, _controller.value);
        return Positioned(
          left: pos.dx,
          top: pos.dy,
          child: child!,
        );
      },
    );
  }
}
