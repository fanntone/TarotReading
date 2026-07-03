import 'dart:math';

import 'package:flutter/material.dart';

import '../data/session.dart';
import '../data/tarot_cards.dart';
import '../theme.dart';
import '../widgets/starfield.dart';
import '../widgets/tarot_card_face.dart';
import 'reveal_screen.dart';

/// 第三幕・抽牌：22 張牌扇形展開，憑直覺挑選。
class DrawScreen extends StatefulWidget {
  final ReadingSession session;
  const DrawScreen({super.key, required this.session});

  @override
  State<DrawScreen> createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> {
  late final List<TarotCard> _deck;
  final List<int> _picked = []; // 扇形位置索引，依挑選順序

  static const _cardW = 64.0;

  @override
  void initState() {
    super.initState();
    _deck = List.of(majorArcana)..shuffle(Random());
  }

  int get _needed => widget.session.cardCount;
  bool get _done => _picked.length == _needed;

  void _pick(int fanIndex) {
    if (_done || _picked.contains(fanIndex)) return;
    setState(() => _picked.add(fanIndex));
    if (_picked.length == _needed) {
      Future.delayed(const Duration(milliseconds: 950), () {
        if (!mounted) return;
        final positions = widget.session.spread == SpreadType.three
            ? threeSpreadPositions
            : ['today'];
        final drawn = [
          for (var i = 0; i < _picked.length; i++)
            DrawnCard(_deck[_picked[i]], positions[i]),
        ];
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (_, _, _) =>
                RevealScreen(session: widget.session, drawn: drawn),
            transitionsBuilder: (_, anim, _, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      });
    }
  }

  /// 扇形上第 i 張卡的位置與角度。
  ({Offset pos, double angle}) _fanSlot(Size size, int i) {
    const n = 22;
    final spread = min(1.25, size.width / 320); // 螢幕越窄扇形越收
    final angle = (-0.62 + 1.24 * i / (n - 1)) * spread;
    final pivot = Offset(size.width / 2, size.height + 210);
    const radius = 330.0;
    return (
      pos: Offset(
        pivot.dx + radius * sin(angle) - _cardW / 2,
        pivot.dy - radius * cos(angle) - _cardW / kCardAspect / 2,
      ),
      angle: angle,
    );
  }

  /// 被選中的第 j 張卡飛到上方牌位。
  Offset _slotPos(Size size, int j) {
    const w = 78.0;
    final centers = _needed == 1
        ? [size.width / 2]
        : [size.width * 0.24, size.width * 0.5, size.width * 0.76];
    return Offset(centers[j] - w / 2, size.height * 0.16);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: const Alignment(0, -0.88),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '憑直覺，抽出 $_needed 張牌',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '已選 ${_picked.length} / $_needed',
                      style: const TextStyle(
                          fontSize: 13, color: StarTheme.muted, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
              // 扇形牌 + 已選牌（AnimatedPositioned 飛行）
              for (var i = 0; i < 22; i++) _buildCard(size, i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Size size, int fanIndex) {
    final pickedOrder = _picked.indexOf(fanIndex);
    final isPicked = pickedOrder >= 0;
    final slot = _fanSlot(size, fanIndex);
    final target = isPicked ? _slotPos(size, pickedOrder) : slot.pos;

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      left: target.dx,
      top: target.dy,
      child: GestureDetector(
        onTap: () => _pick(fanIndex),
        child: AnimatedRotation(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
          turns: isPicked ? 0 : slot.angle / (2 * pi),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 650),
            scale: isPicked ? 78.0 / _cardW : 1,
            alignment: Alignment.topLeft,
            child: TarotCardBack(width: _cardW, glowing: isPicked),
          ),
        ),
      ),
    );
  }
}
