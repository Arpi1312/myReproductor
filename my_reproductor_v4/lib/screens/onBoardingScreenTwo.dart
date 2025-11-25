import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/screens/homeScreen.dart';
import 'package:mi_Reproductor_V4/utils/constants/colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Onboardingscreentwo extends StatelessWidget {
  final String nombre;

  const Onboardingscreentwo({super.key, required this.nombre});

  Future<void> _pedirPermisosYGuardar(BuildContext context) async {
    bool granted = false;

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdk = androidInfo.version.sdkInt;

      if (sdk >= 33) {
        // Android 13+
        final audio = await Permission.audio.request();
        final images = await Permission.photos.request();

        granted = audio.isGranted && images.isGranted;
      } else {
        // Android 12 o menor
        final storage = await Permission.storage.request();
        granted = storage.isGranted;
      }
    }

    if (granted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_seen', true);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Homescreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Necesitamos permisos para acceder a tu música e imágenes'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BColors.customGradient(
          const Color(0xffB52525),
          const Color(0xff2d104f),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                "Hola $nombre. \nAntes de continuar, necesitamos acceder a tus oscuros gustos musicales",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ElevatedButton(
                onPressed: () => _pedirPermisosYGuardar(context),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Colors.white, width: 2),
                  ),
                  backgroundColor: const Color.fromARGB(50, 255, 255, 255),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 30,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text("Permitir acceso a mi música"),
                      SizedBox(width: 10),
                      Icon(Icons.music_note),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
