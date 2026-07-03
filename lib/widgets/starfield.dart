import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// 閃爍星空背景。鋪在夜空漸層之上、內容之下。
class Starfield extends StatefulWidget {
  final int count;
  const Starfield({super.key, this.count = 46});

  @override
  State<Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<Starfield>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    final rng = Random(7);
    _stars = List.generate(widget.count, (_) => _Star(rng));
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _StarfieldPainter(_stars, _controller.value),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _Star {
  final double x, y, radius, phase;
  final Color color;

  _Star(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        radius = 0.6 + rng.nextDouble() * 1.3,
        phase = rng.nextDouble(),
        color = switch (rng.nextInt(4)) {
          0 => StarTheme.goldPale,
          1 => StarTheme.lavender,
          _ => Colors.white,
        };
}

class _StarfieldPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  _StarfieldPainter(this.stars, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final s in stars) {
      final tw = 0.5 + 0.5 * sin(2 * pi * (t + s.phase));
      paint.color = s.color.withValues(alpha: 0.15 + 0.6 * tw);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter oldDelegate) => oldDelegate.t != t;
}

/// 夜空背景（漸層 + 星空），各畫面共用。
class NightBackground extends StatelessWidget {
  final Widget child;
  const NightBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: StarTheme.nightGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [const Starfield(), child],
      ),
    );
  }
}
