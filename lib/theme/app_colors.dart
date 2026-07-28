import 'package:flutter/material.dart';

/// Colors extracted from the QueueHealth Figma export.
class AppColors {
  AppColors._();

  static const navy = Color(0xFF1C343F);
  static const navyDark = Color(0xFF19323C);
  static const teal = Color(0xFF49A5AB);
  static const tealLight = Color(0xFF66AFB5);
  static const green = Color(0xFF96D03C);

  static const offWhite = Color(0xFFF1F1F1);
  static const lightBlueGray = Color(0xFFE2EAEB);
  static const lightGray = Color(0xFFD2DBDC);
  static const neutralGray = Color(0xFFD9D9D9);

  static const mediumGray = Color(0xFF626262);
  static const darkGray = Color(0xFF404040);
  static const nearBlack = Color(0xFF181B1B);
  static const mutedGray = Color(0xFF999999);

  static const cyanChip = Color(0xFF89D7DC);

  // Manchester-style triage urgency palette.
  static const riskBlue = Color(0xFF6EB6E8);
  static const riskGreen = Color(0xFFAADA77);
  static const riskYellow = Color(0xFFEAE677);
  static const riskOrange = Color(0xFFE8B965);
  static const riskRed = Color(0xFFEF4848);

  static const shadow = Color(0x3F000000);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4988A5), Color(0xFF325E72), navy],
  );
}
