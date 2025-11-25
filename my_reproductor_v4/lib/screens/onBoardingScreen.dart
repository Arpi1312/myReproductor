import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/screens/onBoardingScreenTwo.dart';
import 'package:mi_Reproductor_V4/utils/constants/colors.dart';
import 'package:mi_Reproductor_V4/utils/helpers/helperFunction.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController myController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    myController.dispose();
    super.dispose();
  }

  // Guardar nombre en SharedPreferences
  Future<void> _guardarNombre(String nombre) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nombre_usuario', nombre);
  }

  // Función que valida y navega
  void _continuar() async {
    String nombre = myController.text.trim();
    if (nombre.isNotEmpty) {
      await _guardarNombre(nombre);
      BHelperFunctions.navigateToScreen(context, Onboardingscreentwo(nombre: nombre));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe tu nombre')),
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
            const Padding(
              padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
              child: Text(
                "Ayúdanos con tu nombre...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TextField(
                controller: myController,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.normal,
                ),
                decoration: InputDecoration(
                  hintText: 'Tu Nombre',
                  hintStyle: const TextStyle(
                    color: Color.fromARGB(255, 153, 153, 153),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_right, color: Colors.white),
                    onPressed: _continuar,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white12,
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
