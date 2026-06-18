import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/main_scaffold.dart';

class KamieniarzApp extends StatelessWidget {
  const KamieniarzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kamieniarz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainScaffold(),
    );
  }
}
