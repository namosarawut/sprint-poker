import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';

/// A small drawing of something people can throw at each other.
class ItemIcon extends StatelessWidget {
  final ThrowableItem item;
  final double size;

  const ItemIcon({super.key, required this.item, this.size = 24});

  @override
  Widget build(BuildContext context) {
    if (item == ThrowableItem.heart) return Icon(Icons.favorite, size: size, color: const Color(0xffE0445A));
    return CustomPaint(
      size: Size.square(size),
      painter: item == ThrowableItem.tomato ? const _TomatoPainter() : const _PaperPainter(),
    );
  }
}

class _TomatoPainter extends CustomPainter {
  const _TomatoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.drawOval(Rect.fromLTWH(2 * s, 5 * s, 20 * s, 17 * s), Paint()..color = const Color(0xffD8392B));
    canvas.drawOval(Rect.fromLTWH(6 * s, 9 * s, 4 * s, 5 * s), Paint()..color = const Color(0x55FFFFFF));
    final leaves = Path();
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi / 5;
      final radius = i.isEven ? 6.5 * s : 2 * s;
      final point = Offset(12 * s + radius * math.cos(angle), 6.5 * s + radius * 0.55 * math.sin(angle));
      i == 0 ? leaves.moveTo(point.dx, point.dy) : leaves.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(leaves..close(), Paint()..color = const Color(0xff3F7D3A));
  }

  @override
  bool shouldRepaint(_TomatoPainter oldDelegate) => false;
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    Path shape(List<Offset> points) => Path()..addPolygon([for (final p in points) p * s], true);
    final ball = shape(const [
      Offset(7, 3), Offset(14, 2), Offset(20, 6), Offset(22, 13), //
      Offset(18, 20), Offset(11, 22), Offset(4, 18), Offset(2, 10),
    ]);
    canvas.drawPath(ball, Paint()..color = Colors.white);
    final shade = shape(const [Offset(22, 13), Offset(18, 20), Offset(11, 22), Offset(13, 13)]);
    canvas.drawPath(shade, Paint()..color = const Color(0xffDCDAD0));
    final fold = Paint()
      ..color = const Color(0xff8B8D80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * s;
    canvas.drawPath(ball, fold);
    canvas.drawPath(
        Path()
          ..addPolygon([for (final p in const [Offset(7, 3), Offset(13, 13), Offset(22, 13)]) p * s], false)
          ..addPolygon([for (final p in const [Offset(2, 10), Offset(13, 13), Offset(11, 22)]) p * s], false),
        fold);
  }

  @override
  bool shouldRepaint(_PaperPainter oldDelegate) => false;
}

/// Flies from one seat to another, then lands: tomatoes splash, hearts float
/// up and paper bounces off.
class ThrownItem extends StatefulWidget {
  final ThrowableItem item;
  final Offset from;
  final Offset to;
  final VoidCallback onDone;

  const ThrownItem({super.key, required this.item, required this.from, required this.to, required this.onDone});

  @override
  State<ThrownItem> createState() => _ThrownItemState();
}

class _ThrownItemState extends State<ThrownItem> with SingleTickerProviderStateMixin {
  static const _landing = 0.45;
  static const _size = 32.0;

  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Skip the flight for people who asked their system for less motion.
    _controller.forward(from: MediaQuery.disableAnimationsOf(context) ? _landing : 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        var position = widget.to;
        var turn = 0.0;
        var opacity = 1.0;
        var scale = 1.0;
        var splash = 0.0;
        if (t < _landing) {
          final flight = t / _landing;
          final height = 40 + (widget.to - widget.from).distance * 0.2;
          position = Offset.lerp(widget.from, widget.to, flight)! - Offset(0, height * 4 * flight * (1 - flight));
          turn = flight * 4 * math.pi;
        } else {
          final after = (t - _landing) / (1 - _landing);
          opacity = 1 - Curves.easeIn.transform(after);
          switch (widget.item) {
            case ThrowableItem.tomato:
              splash = Curves.easeOut.transform(math.min(1, after * 4));
            case ThrowableItem.heart:
              position -= Offset(0, 36 * after);
              scale = 1 + 0.6 * Curves.easeOut.transform(after);
            case ThrowableItem.paper:
              final side = widget.from.dx <= widget.to.dx ? -1 : 1;
              position += Offset(side * 40 * after, -24 * math.sin(after * math.pi) + 40 * after * after);
              turn = after * 2 * math.pi;
          }
        }
        return Positioned(
          left: position.dx - _size,
          top: position.dy - _size,
          width: _size * 2,
          height: _size * 2,
          child: IgnorePointer(
            child: Opacity(
              opacity: opacity,
              child: splash > 0
                  ? CustomPaint(painter: _SplashPainter(splash))
                  : Center(
                      child: Transform.rotate(
                        angle: widget.item == ThrowableItem.heart ? 0 : turn,
                        child: Transform.scale(scale: scale, child: ItemIcon(item: widget.item, size: _size)),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _SplashPainter extends CustomPainter {
  final double progress;

  const _SplashPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()..color = const Color(0xffD8392B);
    canvas.drawCircle(center, size.width * 0.3 * progress, paint);
    for (var i = 0; i < 9; i++) {
      final angle = i * 2 * math.pi / 9 + (i % 3) * 0.2;
      final distance = size.width * (0.3 + 0.08 * (i % 3)) * progress;
      canvas.drawCircle(center + Offset.fromDirection(angle, distance), size.width * (0.05 + 0.03 * (i % 3)), paint);
    }
    final seeds = Paint()..color = const Color(0xffF6C667);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(center + Offset.fromDirection(i * 1.3, size.width * 0.15 * progress), 2, seeds);
    }
  }

  @override
  bool shouldRepaint(_SplashPainter oldDelegate) => oldDelegate.progress != progress;
}

/// Shakes its child each time [count] goes up.
class Shake extends StatefulWidget {
  final int count;
  final Widget child;

  const Shake({super.key, required this.count, required this.child});

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count && !MediaQuery.disableAnimationsOf(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Transform.rotate(angle: math.sin(t * 10 * math.pi) * 0.22 * (1 - t), child: child);
      },
      child: widget.child,
    );
  }
}

/// One burst of confetti over the whole area, for a unanimous vote.
class Confetti extends StatefulWidget {
  final VoidCallback onDone;

  const Confetti({super.key, required this.onDone});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    })
    ..forward();
  final int _seed = math.Random().nextInt(1 << 30);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _ConfettiPainter(_controller, _seed));
}

class _ConfettiPainter extends CustomPainter {
  static const _colors = [
    Color(0xffF5C50F), Color(0xff303224), Color(0xffE0445A), Color(0xff3E8EDE), Color(0xff4BA36B), //
  ];

  final Animation<double> time;
  final int seed;

  _ConfettiPainter(this.time, this.seed) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final t = time.value * 3.2;
    final fade = ((3.2 - t) / 0.6).clamp(0.0, 1.0);
    for (var i = 0; i < 140; i++) {
      // Half of the pieces burst from each lower corner towards the middle.
      final fromLeft = i.isEven;
      final speedX = size.width * (0.15 + 0.5 * random.nextDouble());
      final speedY = size.height * (0.9 + 0.9 * random.nextDouble());
      final spin = 2 + 8 * random.nextDouble();
      final length = 6 + 6 * random.nextDouble();
      final slowed = 1 - math.exp(-1.6 * t);
      final x = (fromLeft ? 0 : size.width) + (fromLeft ? 1 : -1) * speedX * slowed;
      final y = size.height - speedY * slowed + size.height * 0.16 * t * t;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin * t);
      canvas.scale(1, math.cos(spin * t * 1.3));
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: length, height: length * 0.6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.seed != seed;
}
