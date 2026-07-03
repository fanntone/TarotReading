import 'package:flutter/material.dart';

import '../data/tarot_cards.dart';
import '../theme.dart';
import '../widgets/starfield.dart';
import '../widgets/tarot_card_face.dart';

/// 牌庫一覽：22 張大阿爾克那逐張檢視（也作為卡面資產的驗證頁）。
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('牌庫一覽',
            style: TextStyle(fontSize: 16, letterSpacing: 3)),
        backgroundColor: Colors.transparent,
        foregroundColor: StarTheme.ink,
      ),
      extendBodyBehindAppBar: true,
      body: NightBackground(
        child: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              childAspectRatio: kCardAspect,
            ),
            itemCount: majorArcana.length,
            itemBuilder: (context, i) {
              final card = majorArcana[i];
              return GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TarotCardFace(card: card, width: 230),
                        const SizedBox(height: 12),
                        Text(
                          card.keywords.join(' · '),
                          style: const TextStyle(
                              color: StarTheme.lavender, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                child: TarotCardFace(card: card, width: 100),
              );
            },
          ),
        ),
      ),
    );
  }
}
