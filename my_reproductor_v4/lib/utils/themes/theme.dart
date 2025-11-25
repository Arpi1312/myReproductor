import 'package:flutter/material.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/appBar_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/bottomSheet_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/checkBox_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/chip_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/elevatedButton_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/outlinedButton_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/textField_theme.dart';
import 'package:mi_Reproductor_V4/utils/themes/custom_themes/text_theme.dart';

class BAppTheme {
  BAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Fredoka',
    brightness: Brightness.light,
    primaryColor: Colors.blue,
    scaffoldBackgroundColor: Colors.white,
    textTheme: BTextTheme.lightTextTheme,
    chipTheme: BChipTheme.lightChipTheme,
    appBarTheme: BAppBar.lightAppBarTheme,
    checkboxTheme: BCheckBoxTheme.lightCheckBoxTheme,
    bottomSheetTheme: BBottomSheetTheme.lightBottomSheetTheme,
    elevatedButtonTheme: BElevatedButtonTheme.lightElevatedButtonTheme,
    outlinedButtonTheme: BOutlinedButtonTheme.lightOutlinedButtonTheme,
    inputDecorationTheme: BTextFieldTheme.lightInputDecorationTheme,
  );
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Fredoka',
    brightness: Brightness.dark,
    primaryColor: Colors.blue,
    scaffoldBackgroundColor: Colors.black,
    textTheme: BTextTheme.darkTextTheme,
    chipTheme: BChipTheme.darkChipTheme,
    appBarTheme: BAppBar.darkAppBarTheme,
    checkboxTheme: BCheckBoxTheme.darkCheckBoxTheme,
    bottomSheetTheme: BBottomSheetTheme.darkBottomSheetTheme,
    elevatedButtonTheme: BElevatedButtonTheme.darkElevatedButtonTheme,
    outlinedButtonTheme: BOutlinedButtonTheme.darkOutlinedButtonTheme,
    inputDecorationTheme: BTextFieldTheme.darkInputDecorationTheme,
  );
}
