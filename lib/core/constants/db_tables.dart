/// Table names. Each table is created by its feature's migration.
abstract final class DbTables {
  static const savedPlaces = 'saved_places';
  static const recentSearches = 'recent_searches';
  static const ridesCache = 'rides_cache';
  static const fareConfig = 'fare_config';

  /// Tables holding one user's data. They have no uid column, so they are all
  /// cleared on sign-out.
  static const userScoped = [savedPlaces, recentSearches];
}
