import 'package:flutter/painting.dart';

/// Raw design values. The only file allowed to contain color literals.
abstract final class AppPalette {
  static const Color primary = Color(0xFFFFB300);
  static const Color ink = Color(0xFF16150F);
  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);

  // Vehicle colours: the real paint colour, so identical in both themes.
  static const Color vehicleWhite = Color(0xFFFFFFFF);
  static const Color vehicleBlack = Color(0xFF16150F);
  static const Color vehicleSilver = Color(0xFFBDBDB8);
  static const Color vehicleGrey = Color(0xFF6B6860);
  static const Color vehicleRed = Color(0xFFB3261E);
  static const Color vehicleBlue = Color(0xFF2152CC);

  // Light
  static const Color lightBackground = Color(0xFFF7F6F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOutline = Color(0xFFE8E5DD);
  static const Color lightOutlineVariant = Color(0xFFF0EEE8);
  static const Color lightOutlineStrong = Color(0xFFC9C5BA);
  static const Color lightMuted = Color(0xFF6B6860);
  static const Color lightHandle = Color(0xFFD9D6CD);
  static const Color lightRaised = Color(0xFFF3F1EC);
  static const Color lightSurfaceContainerHigh = Color(0xFFEFECE5);
  static const Color lightSelectedSurface = Color(0xFFFFFBEF);
  static const Color lightAccent = Color(0xFF8A5A00);
  static const Color lightOnStrongAccent = primary;
  static const Color lightAccentContainer = Color(0xFFFFF3D1);
  static const Color lightSuccess = Color(0xFF17744B);
  static const Color lightSuccessContainer = Color(0xFFE3F2EA);
  static const Color lightDanger = Color(0xFFD93025);
  static const Color lightDangerText = Color(0xFFB3261E);
  static const Color lightDangerContainer = Color(0xFFFCE5E3);
  static const Color lightLocation = Color(0xFF2F6BFF);
  static const Color lightLocationContainer = Color(0xFFE3EBFF);
  static const Color lightOnLocationContainer = Color(0xFF2152CC);
  static const Color lightMapCanvas = Color(0xFFECEAE3);
  static const Color lightMapRoute = Color(0xFF16150F);
  static const Color lightMapRouteCasing = Color(0xFFFFFFFF);
  static const Color lightMapRouteTravelled = Color(0xFFB8B5AC);
  static const Color lightMapCar = Color(0xFF16150F);
  static const Color lightMapCarGlass = Color(0xFF8D8A80);
  static const Color lightChartBar = lightOutlineStrong;

  // Dark
  static const Color darkBackground = Color(0xFF0E0E0C);
  static const Color darkOnStrongAccent = Color(0xFF8A5A00);
  static const Color darkSurface = Color(0xFF1A1A17);
  static const Color darkOutline = Color(0xFF2E2D28);
  static const Color darkOutlineStrong = Color(0xFF3A3934);
  static const Color darkChartBar = Color(0xFF3A3934);
  static const Color darkMuted = Color(0xFFA29E94);
  static const Color darkHandle = Color(0xFF3A3934);
  static const Color darkRaised = Color(0xFF24231F);
  static const Color darkOnSurface = Color(0xFFF4F2EC);
  // derived: not in design
  static const Color darkSelectedSurface = Color(0x1FFFB300);
  // derived: not in design
  static const Color darkAccentContainer = Color(0x29FFB300);
  static const Color darkSuccess = Color(0xFF5BD18F);
  // derived: not in design
  static const Color darkSuccessContainer = Color(0x2E5BD18F);
  static const Color darkDangerText = Color(0xFFFF8A80);
  static const Color darkLocation = Color(0xFF2F6BFF);
  // derived: not in design
  static const Color darkLocationContainer = Color(0x332F6BFF);
  // derived: not in design
  static const Color darkOnLocationContainer = Color(0xFF8FB0FF);
  static const Color darkMapCanvas = Color(0xFF17181B);
  static const Color darkMapRoute = Color(0xFFF4F2EC);
  static const Color darkMapRouteCasing = Color(0xFF0E0E0C);
  static const Color darkMapRouteTravelled = Color(0xFF4A4A48);
  static const Color darkMapCar = Color(0xFFE9E6DE);
  static const Color darkMapCarGlass = Color(0xFF3A3B40);
}
