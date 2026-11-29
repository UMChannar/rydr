import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_palette.dart';

/// Semantic colors that Material's [ColorScheme] has no slot for.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.outline,
    required this.outlineStrong,
    required this.controlBorder,
    required this.handle,
    required this.raised,
    required this.selectedSurface,
    required this.accent,
    required this.accentContainer,
    required this.strong,
    required this.onStrong,
    required this.onStrongAccent,
    required this.success,
    required this.successContainer,
    required this.danger,
    required this.onDanger,
    required this.location,
    required this.locationContainer,
    required this.onLocationContainer,
    required this.mapCanvas,
    required this.mapRoute,
    required this.mapRouteCasing,
    required this.mapRouteTravelled,
    required this.mapCar,
    required this.mapCarGlass,
    required this.chartBar,
  });

  static const AppColors light = AppColors(
    background: AppPalette.lightBackground,
    surface: AppPalette.lightSurface,
    ink: AppPalette.ink,
    muted: AppPalette.lightMuted,
    outline: AppPalette.lightOutline,
    outlineStrong: AppPalette.lightOutlineStrong,
    controlBorder: AppPalette.lightOutline,
    handle: AppPalette.lightHandle,
    raised: AppPalette.lightRaised,
    selectedSurface: AppPalette.lightSelectedSurface,
    accent: AppPalette.lightAccent,
    accentContainer: AppPalette.lightAccentContainer,
    strong: AppPalette.ink,
    onStrong: AppPalette.white,
    onStrongAccent: AppPalette.lightOnStrongAccent,
    success: AppPalette.lightSuccess,
    successContainer: AppPalette.lightSuccessContainer,
    danger: AppPalette.lightDanger,
    onDanger: AppPalette.white,
    location: AppPalette.lightLocation,
    locationContainer: AppPalette.lightLocationContainer,
    onLocationContainer: AppPalette.lightOnLocationContainer,
    mapCanvas: AppPalette.lightMapCanvas,
    mapRoute: AppPalette.lightMapRoute,
    mapRouteCasing: AppPalette.lightMapRouteCasing,
    mapRouteTravelled: AppPalette.lightMapRouteTravelled,
    mapCar: AppPalette.lightMapCar,
    mapCarGlass: AppPalette.lightMapCarGlass,
    chartBar: AppPalette.lightChartBar,
  );

  static const AppColors dark = AppColors(
    background: AppPalette.darkBackground,
    surface: AppPalette.darkSurface,
    ink: AppPalette.darkOnSurface,
    muted: AppPalette.darkMuted,
    outline: AppPalette.darkOutline,
    outlineStrong: AppPalette.darkOutlineStrong,
    controlBorder: AppPalette.darkOutlineStrong,
    handle: AppPalette.darkHandle,
    raised: AppPalette.darkRaised,
    selectedSurface: AppPalette.darkSelectedSurface,
    accent: AppPalette.primary,
    accentContainer: AppPalette.darkAccentContainer,
    strong: AppPalette.darkOnSurface,
    onStrong: AppPalette.ink,
    onStrongAccent: AppPalette.darkOnStrongAccent,
    success: AppPalette.darkSuccess,
    successContainer: AppPalette.darkSuccessContainer,
    danger: AppPalette.lightDanger,
    onDanger: AppPalette.white,
    location: AppPalette.darkLocation,
    locationContainer: AppPalette.darkLocationContainer,
    onLocationContainer: AppPalette.darkOnLocationContainer,
    mapCanvas: AppPalette.darkMapCanvas,
    mapRoute: AppPalette.darkMapRoute,
    mapRouteCasing: AppPalette.darkMapRouteCasing,
    mapRouteTravelled: AppPalette.darkMapRouteTravelled,
    mapCar: AppPalette.darkMapCar,
    mapCarGlass: AppPalette.darkMapCarGlass,
    chartBar: AppPalette.darkChartBar,
  );

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color outline;
  final Color outlineStrong;
  final Color controlBorder;
  final Color handle;
  final Color raised;
  final Color selectedSurface;
  final Color accent;
  final Color accentContainer;
  final Color strong;
  final Color onStrong;
  final Color onStrongAccent;
  final Color success;
  final Color successContainer;
  final Color danger;
  final Color onDanger;
  final Color location;
  final Color locationContainer;
  final Color onLocationContainer;
  final Color mapCanvas;
  final Color mapRoute;
  final Color mapRouteCasing;
  final Color mapRouteTravelled;
  final Color mapCar;
  final Color mapCarGlass;

  /// The bars of a chart other than the highlighted one.
  final Color chartBar;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? outline,
    Color? outlineStrong,
    Color? controlBorder,
    Color? handle,
    Color? raised,
    Color? selectedSurface,
    Color? accent,
    Color? accentContainer,
    Color? strong,
    Color? onStrong,
    Color? onStrongAccent,
    Color? success,
    Color? successContainer,
    Color? danger,
    Color? onDanger,
    Color? location,
    Color? locationContainer,
    Color? onLocationContainer,
    Color? mapCanvas,
    Color? mapRoute,
    Color? mapRouteCasing,
    Color? mapRouteTravelled,
    Color? mapCar,
    Color? mapCarGlass,
    Color? chartBar,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      outline: outline ?? this.outline,
      outlineStrong: outlineStrong ?? this.outlineStrong,
      controlBorder: controlBorder ?? this.controlBorder,
      handle: handle ?? this.handle,
      raised: raised ?? this.raised,
      selectedSurface: selectedSurface ?? this.selectedSurface,
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
      strong: strong ?? this.strong,
      onStrong: onStrong ?? this.onStrong,
      onStrongAccent: onStrongAccent ?? this.onStrongAccent,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      location: location ?? this.location,
      locationContainer: locationContainer ?? this.locationContainer,
      onLocationContainer: onLocationContainer ?? this.onLocationContainer,
      mapCanvas: mapCanvas ?? this.mapCanvas,
      mapRoute: mapRoute ?? this.mapRoute,
      mapRouteCasing: mapRouteCasing ?? this.mapRouteCasing,
      mapRouteTravelled: mapRouteTravelled ?? this.mapRouteTravelled,
      mapCar: mapCar ?? this.mapCar,
      mapCarGlass: mapCarGlass ?? this.mapCarGlass,
      chartBar: chartBar ?? this.chartBar,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineStrong: Color.lerp(outlineStrong, other.outlineStrong, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      handle: Color.lerp(handle, other.handle, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      selectedSurface: Color.lerp(selectedSurface, other.selectedSurface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      strong: Color.lerp(strong, other.strong, t)!,
      onStrong: Color.lerp(onStrong, other.onStrong, t)!,
      onStrongAccent: Color.lerp(onStrongAccent, other.onStrongAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      location: Color.lerp(location, other.location, t)!,
      locationContainer: Color.lerp(
        locationContainer,
        other.locationContainer,
        t,
      )!,
      onLocationContainer: Color.lerp(
        onLocationContainer,
        other.onLocationContainer,
        t,
      )!,
      mapCanvas: Color.lerp(mapCanvas, other.mapCanvas, t)!,
      mapRoute: Color.lerp(mapRoute, other.mapRoute, t)!,
      mapRouteCasing: Color.lerp(mapRouteCasing, other.mapRouteCasing, t)!,
      mapRouteTravelled: Color.lerp(
        mapRouteTravelled,
        other.mapRouteTravelled,
        t,
      )!,
      mapCar: Color.lerp(mapCar, other.mapCar, t)!,
      mapCarGlass: Color.lerp(mapCarGlass, other.mapCarGlass, t)!,
      chartBar: Color.lerp(chartBar, other.chartBar, t)!,
    );
  }
}
