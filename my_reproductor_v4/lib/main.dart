import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/app.dart';
import 'package:mi_Reproductor_V4/clases/audioControllerClass.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final seen = prefs.getBool('onboarding_seen') ?? false;

  AudioController();
  
  runApp(MainApp(seen: seen));
}


