import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/screens/homeScreen.dart';
import 'package:mi_Reproductor_V4/screens/onBoardingScreen.dart';
import 'package:mi_Reproductor_V4/utils/themes/theme.dart';

class MainApp extends StatelessWidget {
  final bool? seen;
  const MainApp({required this.seen, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.system,
      theme: BAppTheme.lightTheme,
      darkTheme: BAppTheme.darkTheme,
      home: retornarPantalla(seen),
    );
  }
}

Widget retornarPantalla(bool? seen) {
  if (seen != null) {
    if (seen) {
      return Homescreen();
    } else {
      return OnboardingScreen();
    }
  } else {
    return OnboardingScreen();
  }
}
