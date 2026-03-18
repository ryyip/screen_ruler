import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/ruler_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 全屏边到边显示，避免系统栏遮挡刻度
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ScreenRulerApp());
}

class ScreenRulerApp extends StatelessWidget {
  const ScreenRulerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '手机尺子',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const RulerScreen(),
    );
  }
}
