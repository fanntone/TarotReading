import 'tarot_cards.dart';

enum SpreadType { three, single }

class ReadingSession {
  final String question;
  final String topicKey;
  final SpreadType spread;

  const ReadingSession({
    required this.question,
    required this.topicKey,
    required this.spread,
  });

  int get cardCount => spread == SpreadType.three ? 3 : 1;
}

class DrawnCard {
  final TarotCard card;
  final String positionKey; // past / present / future / today
  const DrawnCard(this.card, this.positionKey);
}

const Map<String, String> topicLabels = {
  'love': '愛情',
  'career': '事業',
  'wealth': '財運',
  'health': '健康',
  'general': '綜合',
};

const List<String> threeSpreadPositions = ['past', 'present', 'future'];

const Map<String, String> positionLabels = {
  'past': '過 去',
  'present': '現 在',
  'future': '未 來',
  'today': '今日指引',
};

const Map<String, String> topicClosings = {
  'love': '感情的答案從來不在牌裡，而在你願意誠實面對的心裡。願這三張牌陪你溫柔地看清，勇敢地選擇。',
  'career': '牌面指出方向，路還是要自己走。把這份指引化為下一步的行動，你的努力會被時間看見。',
  'wealth': '財富跟著心的秩序流動。照著牌面的提醒調整步調，穩穩地走，豐盛自會靠近。',
  'health': '身體是最誠實的朋友。聽見牌面的提醒，也記得聽見身體的聲音——好好吃飯、好好睡覺、好好愛自己。',
  'general': '牌不決定命運，它只是點亮你心裡本來就有的答案。帶著這份指引，安心地往前走吧。',
};
