import 'dart:math';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/session.dart';
import '../theme.dart';
import '../widgets/starfield.dart';
import '../widgets/tarot_card_face.dart';
import 'gallery_screen.dart';
import 'shuffle_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _questionController = TextEditingController();
  final _speech = SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  String _topicKey = 'general';
  SpreadType _spread = SpreadType.three;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if (status == 'notListening' || status == 'done') {
            if (mounted) setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
    } catch (_) {
      _speechReady = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleListening() async {
    if (!_speechReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('這台裝置的語音辨識暫時無法使用，先用打字或選分類吧')),
      );
      return;
    }
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      listenOptions: SpeechListenOptions(localeId: 'zh_TW'),
      onResult: (result) {
        _questionController.text = result.recognizedWords;
      },
    );
  }

  void _startReading() {
    final session = ReadingSession(
      question: _questionController.text.trim(),
      topicKey: _topicKey,
      spread: _spread,
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ShuffleScreen(session: session)),
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const SizedBox(width: 40),
                          const Expanded(
                            child: Text(
                              '✦ 星語塔羅 ✦',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                letterSpacing: 8,
                                color: Color(0xFFC9B6F0),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: '牌庫一覽',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const GalleryScreen()),
                            ),
                            icon: const Icon(Icons.style_outlined,
                                color: StarTheme.lavenderDim, size: 22),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        '今晚，想問什麼呢？',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '打字、語音，或直接選一個主題',
                        style: TextStyle(fontSize: 13, color: StarTheme.muted),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _questionController,
                        maxLength: 60,
                        style: const TextStyle(fontSize: 15),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: _listening ? '正在聆聽…請說出你的問題' : '輸入你的問題…',
                          hintStyle: const TextStyle(color: StarTheme.muted, fontSize: 14),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.07),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                                color: Color(0x59C9B6F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                                color: Color(0x59C9B6F0)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: StarTheme.gold),
                          ),
                          suffixIcon: IconButton(
                            onPressed: _toggleListening,
                            icon: Icon(
                              _listening ? Icons.mic : Icons.mic_none,
                              color: _listening
                                  ? StarTheme.pink
                                  : StarTheme.lavender,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final entry in topicLabels.entries)
                            _TopicChip(
                              label: entry.value,
                              selected: _topicKey == entry.key,
                              onTap: () =>
                                  setState(() => _topicKey = entry.key),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _SpreadSelector(
                        spread: _spread,
                        onChanged: (s) => setState(() => _spread = s),
                      ),
                      const SizedBox(height: 28),
                      const _CardFanDecoration(),
                      const SizedBox(height: 24),
                      _CtaButton(onPressed: _startReading),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TopicChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? StarTheme.gold
              : StarTheme.gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? StarTheme.gold
                : StarTheme.gold.withValues(alpha: 0.45),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            letterSpacing: 2,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: selected ? const Color(0xFF241A05) : StarTheme.goldSoft,
          ),
        ),
      ),
    );
  }
}

class _SpreadSelector extends StatelessWidget {
  final SpreadType spread;
  final ValueChanged<SpreadType> onChanged;
  const _SpreadSelector({required this.spread, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SpreadOption(
            title: '三張牌陣',
            subtitle: '過去・現在・未來',
            selected: spread == SpreadType.three,
            onTap: () => onChanged(SpreadType.three),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SpreadOption(
            title: '今日一抽',
            subtitle: '單張・每日指引',
            selected: spread == SpreadType.single,
            onTap: () => onChanged(SpreadType.single),
          ),
        ),
      ],
    );
  }
}

class _SpreadOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _SpreadOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? StarTheme.lavender.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? StarTheme.lavender : const Color(0x338F7CCC),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: selected ? StarTheme.ink : StarTheme.muted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1,
                color: selected ? StarTheme.lavender : StarTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardFanDecoration extends StatelessWidget {
  const _CardFanDecoration();

  @override
  Widget build(BuildContext context) {
    const angles = [-14.0, -5.0, 5.0, 14.0];
    return SizedBox(
      height: 96,
      child: ClipRect(
        child: OverflowBox(
          maxHeight: 140,
          alignment: Alignment.topCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final a in angles)
                Transform.translate(
                  offset: Offset(0, a.abs() * 1.1),
                  child: Transform.rotate(
                    angle: a * pi / 180,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: -0),
                      child: TarotCardBack(width: 62),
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

class _CtaButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _CtaButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          gradient: StarTheme.ctaGradient,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE8C06A).withValues(alpha: 0.4),
              blurRadius: 22,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Text(
          '開 始 抽 牌 ✦',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
            color: Color(0xFF2A1C30),
          ),
        ),
      ),
    );
  }
}
