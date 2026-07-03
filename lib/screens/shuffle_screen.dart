import 'dart:math';

import 'package:flutter/material.dart';

import '../data/session.dart';
import '../theme.dart';
import '../widgets/starfield.dart';
import '../widgets/tarot_card_face.dart';
import 'draw_screen.dart';

/// 第二幕・洗牌儀式：卡牌繞星軌旋轉，點擊停止。
class ShuffleScreen extends StatefulWidget {
  final ReadingSession session;
  const ShuffleScreen({super.key, required this.session});

  @override
  State<ShuffleScreen> createState() => _ShuffleScreenState();
}

class _ShuffleScreenState extends State<ShuffleScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbit;
  late final AnimationController _breath;
  bool _stopping = false;

  static const _cardCount = 8;

  @override
  void initState() {
    super.initState();
    _orbit = AnimationController(
        vsync: this, duration: const Duration(seconds: 9))
      ..repeat();
    _breath = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbit.dispose();
    _breath.dispose();
    super.dispose();
  }

  Future<void> _stopShuffle() async {
    if (_stopping) return;
    setState(() => _stopping = true);
    // 緩緩減速停下，再進入抽牌。
    _orbit.stop();
    await _orbit.animateTo(
      (_orbit.value + 0.08).clamp(0.0, 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => DrawScreen(session: widget.session),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final rx = size.width * 0.34;
    final ry = size.height * 0.21;
    final center = Offset(size.width / 2, size.height * 0.46);

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _stopShuffle,
        child: NightBackground(
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _orbit,
                builder: (context, _) {
                  final t = _orbit.value * 2 * pi;
                  return Stack(
                    children: [
                      for (var i = 0; i < _cardCount; i++)
                        _orbitCard(center, rx, ry, t + 2 * pi * i / _cardCount),
                    ],
                  );
                },
              ),
              Align(
                alignment: const Alignment(0, -0.08),
                child: FadeTransition(
                  opacity:
                      Tween(begin: 0.55, end: 1.0).animate(_breath),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('✦',
                          style: TextStyle(
                              color: StarTheme.gold, fontSize: 18)),
                      SizedBox(height: 14),
                      Text(
                        '深呼吸\n在心中默念你的問題',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19,
                          height: 1.7,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.86),
                child: Text(
                  _stopping ? '牌正在停下…' : '準備好了，點擊任一處',
                  style: const TextStyle(
                      fontSize: 13, letterSpacing: 2, color: StarTheme.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orbitCard(Offset center, double rx, double ry, double angle) {
    const w = 58.0;
    final pos = Offset(
      center.dx + rx * cos(angle),
      center.dy + ry * sin(angle),
    );
    // 後方的卡（sin < 0）畫小一點、暗一點，做出星軌深度。
    final depth = (sin(angle) + 1) / 2; // 0=遠 1=近
    final scale = 0.82 + 0.18 * depth;
    return Positioned(
      left: pos.dx - w / 2,
      top: pos.dy - w / kCardAspect / 2,
      child: Opacity(
        opacity: 0.55 + 0.45 * depth,
        child: Transform.rotate(
          angle: cos(angle) * 0.32,
          child: Transform.scale(
            scale: scale,
            child: const TarotCardBack(width: w),
          ),
        ),
      ),
    );
  }
}
