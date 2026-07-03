import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const StarTarotApp());
}

/// 手機優先版面：在寬螢幕（web/桌面）上把內容限制在手機寬度並置中，
/// 同時覆寫 MediaQuery，讓各畫面以 MediaQuery 計算的動畫座標一致。
const double _kMaxContentWidth = 480;

class StarTarotApp extends StatelessWidget {
  const StarTarotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '星語塔羅',
      debugShowCheckedModeBanner: false,
      theme: StarTheme.themeData(),
      builder: (context, child) => ColoredBox(
        color: StarTheme.deepNight,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _kMaxContentWidth),
            child: LayoutBuilder(
              builder: (context, constraints) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(size: constraints.biggest),
                child: child!,
              ),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
