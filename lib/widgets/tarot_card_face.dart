import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/tarot_cards.dart';
import '../theme.dart';

const double kCardAspect = 120 / 190;

/// 深色底的卡面（文字需用淺色）
const Set<int> _darkFaceIds = {2, 9, 13, 15, 16, 17, 18};

/// 卡牌正面：SVG 插畫 + 底部名稱標籤（由 Flutter 疊字，確保中文字型正確）。
class TarotCardFace extends StatelessWidget {
  final TarotCard card;
  final double width;
  const TarotCardFace({super.key, required this.card, required this.width});

  @override
  Widget build(BuildContext context) {
    final dark = _darkFaceIds.contains(card.id);
    final height = width / kCardAspect;
    final enColor = dark ? const Color(0xFFC9B8F0) : const Color(0xFFA8742E);
    final zhColor = dark ? const Color(0xFFE8DEF8) : const Color(0xFF6B4A20);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(card.asset, fit: BoxFit.fill),
          Positioned(
            left: 0,
            right: 0,
            bottom: height * 0.052,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${card.numeral} · ${card.nameEn.toUpperCase()}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: width * 0.062,
                    letterSpacing: width * 0.012,
                    color: enColor,
                  ),
                ),
                SizedBox(height: height * 0.008),
                Text(
                  card.nameZh.split('').join(' '),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.082,
                    letterSpacing: width * 0.02,
                    fontWeight: FontWeight.w600,
                    color: zhColor,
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

/// 卡背。
class TarotCardBack extends StatelessWidget {
  final double width;
  final bool glowing;
  const TarotCardBack({super.key, required this.width, this.glowing = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width / kCardAspect,
      decoration: glowing
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(width * 0.085),
              boxShadow: [
                BoxShadow(
                  color: StarTheme.gold.withValues(alpha: 0.55),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ],
            )
          : null,
      child: SvgPicture.asset('assets/cards/card_back.svg', fit: BoxFit.fill),
    );
  }
}
