import 'package:flutter/material.dart';

import 'screens/signin_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TropicaGuide());
}

class TropicaGuide extends StatelessWidget {
  const TropicaGuide({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "TropicaGuide",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SignInScreen(),
    );
  }
}
