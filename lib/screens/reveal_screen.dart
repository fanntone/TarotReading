import 'dart:math';

import 'package:flutter/material.dart';

import '../data/session.dart';
import '../theme.dart';
import '../widgets/starfield.dart';
import '../widgets/tarot_card_face.dart';
import 'reading_screen.dart';

/// 第四幕・翻牌：點卡 3D 翻轉 + 星光粒子。
class RevealScreen extends StatefulWidget {
  final ReadingSession session;
  final List<DrawnCard> drawn;
  const RevealScreen({super.key, required this.session, required this.drawn});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  late final List<bool> _revealed =
      List.filled(widget.drawn.length, false);

  bool get _allRevealed => _revealed.every((r) => r);

  @override
  Widget build(BuildContext context) {
    final single = widget.drawn.length == 1;
    final screenW = MediaQuery.sizeOf(context).width;
    // 每個牌位佔 cardW+36（光暈邊距）+16（左右 padding），需在螢幕內放下全部
    final cardW = single
        ? 168.0
        : ((screenW - 24) / widget.drawn.length - 52).clamp(64.0, 100.0);
    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 22),
              Text(
                '「${topicLabels[widget.session.topicKey]}」',
                style: const TextStyle(
                    color: StarTheme.goldSoft, fontSize: 14, letterSpacing: 3),
              ),
              if (widget.session.question.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                  child: Text(
                    widget.session.question,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: StarTheme.muted, fontSize: 13, height: 1.5),
                  ),
                ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < widget.drawn.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: _RevealSlot(
                        drawn: widget.drawn[i],
                        width: cardW,
                        revealed: _revealed[i],
                        onRevealed: () => setState(() => _revealed[i] = true),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                _allRevealed ? '牌已到齊' : '輕觸卡牌，翻開命運',
                style: const TextStyle(
                    fontSize: 13, letterSpacing: 2, color: StarTheme.muted),
              ),
              const Spacer(),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                opacity: _allRevealed ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: GestureDetector(
                    onTap: _allRevealed
                        ? () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ReadingScreen(
                                  session: widget.session,
                                  drawn: widget.drawn,
                                ),
                              ),
                            )
                        : null,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        gradient: StarTheme.ctaGradient,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        '查 看 完 整 解 讀 ✦',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: Color(0xFF2A1C30),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 單一牌位：卡背 → 3D 翻轉 → 卡面 + 星光迸發。
class _RevealSlot extends StatefulWidget {
  final DrawnCard drawn;
  final double width;
  final bool revealed;
  final VoidCallback onRevealed;
  const _RevealSlot({
    required this.drawn,
    required this.width,
    required this.revealed,
    required this.onRevealed,
  });

  @override
  State<_RevealSlot> createState() => _RevealSlotState();
}

class _RevealSlotState extends State<_RevealSlot>
    with TickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _burst = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));

  void _startFlip() {
    if (_flip.isAnimating || widget.revealed) return;
    _flip.forward().whenComplete(() {
      widget.onRevealed();
      _burst.forward();
    });
  }

  @override
  void dispose() {
    _flip.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.width / kCardAspect;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _startFlip,
          child: SizedBox(
            width: widget.width + 36,
            height: h + 36,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                AnimatedBuilder(
                  animation: _flip,
                  builder: (context, _) {
                    final t = Curves.easeInOutCubic.transform(_flip.value);
                    final angle = pi * t;
                    final showFace = t > 0.5;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0016)
                        ..rotateY(angle),
                      child: showFace
                          ? Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()..rotateY(pi),
                              child: TarotCardFace(
                                  card: widget.drawn.card,
                                  width: widget.width),
                            )
                          : TarotCardBack(width: widget.width),
                    );
                  },
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _burst,
                      builder: (context, _) => CustomPaint(
                        painter: _StarBurstPainter(
                            _burst.value, widget.drawn.card.id),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          positionLabels[widget.drawn.positionKey]!,
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 3,
            fontWeight: widget.revealed ? FontWeight.w700 : FontWeight.w400,
            color: widget.revealed ? StarTheme.gold : StarTheme.muted,
          ),
        ),
      ],
    );
  }
}

class _StarBurstPainter extends CustomPainter {
  final double t;
  final int seed;
  _StarBurstPainter(this.t, this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t >= 1) return;
    final rng = Random(seed);
    final center = size.center(Offset.zero);
    final paint = Paint();
    const colors = [
      StarTheme.goldPale,
      StarTheme.gold,
      StarTheme.lavender,
      StarTheme.pink,
    ];
    for (var i = 0; i < 14; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 0.55 + rng.nextDouble() * 0.45;
      final dist = Curves.easeOutCubic.transform(t) *
          speed *
          (size.shortestSide * 0.85);
      final pos = center + Offset(cos(angle), sin(angle)) * dist;
      final radius = (1 - t) * (1.6 + rng.nextDouble() * 2.2);
      paint.color =
          colors[i % colors.length].withValues(alpha: (1 - t).clamp(0, 1));
      canvas.drawCircle(pos, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_StarBurstPainter oldDelegate) => oldDelegate.t != t;
}
