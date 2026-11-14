abstract final class Env {
  static const bool demoMode = bool.fromEnvironment('DEMO_MODE');

  static const String mapTileUrlLight = String.fromEnvironment(
    'MAP_TILE_URL_LIGHT',
    defaultValue:
        'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
  );

  static const String mapTileUrlDark = String.fromEnvironment(
    'MAP_TILE_URL_DARK',
    defaultValue: 'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
  );

  static const String osrmBaseUrl = String.fromEnvironment(
    'OSRM_BASE_URL',
    defaultValue: 'https://router.project-osrm.org',
  );

  static const String photonBaseUrl = String.fromEnvironment(
    'PHOTON_BASE_URL',
    defaultValue: 'https://photon.komoot.io',
  );

  static const String nominatimBaseUrl = String.fromEnvironment(
    'NOMINATIM_BASE_URL',
    defaultValue: 'https://nominatim.openstreetmap.org',
  );

  /// Optional. Given to every simulated driver; empty disables the Call button.
  static const String demoDriverPhone = String.fromEnvironment(
    'DEMO_DRIVER_PHONE',
  );

  static const String httpUserAgent = String.fromEnvironment(
    'HTTP_USER_AGENT',
    defaultValue: 'rydr-portfolio-demo/1.0 (com.umchannar.rydr)',
  );
}
