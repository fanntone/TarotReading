import 'package:flutter/material.dart';

import '../data/session.dart';
import '../theme.dart';
import '../widgets/starfield.dart';
import '../widgets/tarot_card_face.dart';
import 'home_screen.dart';

/// 第五幕・解讀：逐張牌義 + 綜合訊息。
class ReadingScreen extends StatelessWidget {
  final ReadingSession session;
  final List<DrawnCard> drawn;
  const ReadingScreen({super.key, required this.session, required this.drawn});

  @override
  Widget build(BuildContext context) {
    final isThree = drawn.length == 3;
    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '✦ ${topicLabels[session.topicKey]}指引 ✦',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w700,
                    color: StarTheme.goldSoft,
                  ),
                ),
                if (session.question.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      '「${session.question}」',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: StarTheme.muted, fontSize: 13.5, height: 1.6),
                    ),
                  ),
                const SizedBox(height: 26),
                for (final d in drawn) ...[
                  _CardSection(drawn: d, topicKey: session.topicKey),
                  const SizedBox(height: 22),
                ],
                if (isThree) _SummarySection(session: session, drawn: drawn),
                const SizedBox(height: 26),
                const Text(
                  '本內容僅供娛樂與自我探索參考',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Color(0x808F7CCC)),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: StarTheme.gold, width: 1.2),
                    ),
                    child: const Text(
                      '再 抽 一 次 ✦',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        letterSpacing: 4,
                        color: StarTheme.gold,
                        fontWeight: FontWeight.w600,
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

class _CardSection extends StatelessWidget {
  final DrawnCard drawn;
  final String topicKey;
  const _CardSection({required this.drawn, required this.topicKey});

  @override
  Widget build(BuildContext context) {
    final card = drawn.card;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x333B2D6B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TarotCardFace(card: card, width: 92),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      positionLabels[drawn.positionKey]!,
                      style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 3,
                        color: StarTheme.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      card.nameZh,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${card.numeral} · ${card.nameEn}',
                      style: const TextStyle(
                          fontSize: 12, color: StarTheme.muted, letterSpacing: 1),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final k in card.keywords)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              color: StarTheme.lavender.withValues(alpha: 0.14),
                            ),
                            child: Text(
                              k,
                              style: const TextStyle(
                                  fontSize: 11.5, color: StarTheme.lavender),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            card.core,
            style: const TextStyle(
                fontSize: 13.5, height: 1.8, color: StarTheme.muted),
          ),
          const SizedBox(height: 12),
          Text(
            card.topics[topicKey]!,
            style: const TextStyle(fontSize: 14.5, height: 1.9),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: StarTheme.gold.withValues(alpha: 0.4)),
            ),
            child: Text(
              _positionText(),
              style: const TextStyle(
                  fontSize: 13, height: 1.7, color: StarTheme.goldSoft),
            ),
          ),
        ],
      ),
    );
  }

  String _positionText() {
    if (drawn.positionKey == 'today') {
      return '今日訊息：${drawn.card.positions['present']!}';
    }
    return drawn.card.positions[drawn.positionKey]!;
  }
}

class _SummarySection extends StatelessWidget {
  final ReadingSession session;
  final List<DrawnCard> drawn;
  const _SummarySection({required this.session, required this.drawn});

  @override
  Widget build(BuildContext context) {
    final past = drawn[0].card;
    final present = drawn[1].card;
    final future = drawn[2].card;
    final story = '${past.positions['past']!}'
        '${present.positions['present']!}'
        '${future.positions['future']!}';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [
            StarTheme.surfaceHigh.withValues(alpha: 0.55),
            StarTheme.surface.withValues(alpha: 0.55),
          ],
        ),
        border: Border.all(color: StarTheme.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✦ 綜合訊息',
            style: TextStyle(
              fontSize: 15,
              letterSpacing: 3,
              fontWeight: FontWeight.w700,
              color: StarTheme.gold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${past.nameZh} → ${present.nameZh} → ${future.nameZh}',
            style: const TextStyle(
                fontSize: 12.5, color: StarTheme.lavender, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          Text(story, style: const TextStyle(fontSize: 14.5, height: 1.95)),
          const SizedBox(height: 12),
          Text(
            topicClosings[session.topicKey]!,
            style: const TextStyle(
                fontSize: 13.5, height: 1.85, color: StarTheme.muted),
          ),
        ],
      ),
    );
  }
}
