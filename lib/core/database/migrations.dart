import 'package:rydr/core/constants/db_tables.dart';

/// Schema migrations keyed by version. v1 is an empty baseline; each feature
/// appends the next version (N+1) with its own tables. Never edit a version
/// that has been merged.
const Map<int, List<String>> kMigrations = {
  1: <String>[],
  2: <String>[
    '''
CREATE TABLE ${DbTables.savedPlaces} (
  id TEXT PRIMARY KEY,
  kind TEXT NOT NULL,
  place_id TEXT NOT NULL,
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
    'CREATE UNIQUE INDEX idx_saved_places_kind_unique '
        "ON ${DbTables.savedPlaces}(kind) WHERE kind IN ('home', 'work')",
    '''
CREATE TABLE ${DbTables.recentSearches} (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  last_used_at INTEGER NOT NULL
)''',
    'CREATE INDEX idx_recent_searches_last_used_at '
        'ON ${DbTables.recentSearches}(last_used_at DESC)',
  ],
  3: <String>[
    // Natural key (one row per ride type); a cache of the config doc, so no
    // is_deleted / sync_status.
    '''
CREATE TABLE ${DbTables.fareConfig} (
  ride_type TEXT PRIMARY KEY,
  base_fare INTEGER NOT NULL,
  per_km INTEGER NOT NULL,
  per_minute INTEGER NOT NULL,
  minimum_fare INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
  ],
  4: <String>[
    // A cache of the signed-in user's trip history: no is_deleted /
    // sync_status, but rows belong to one user, so sign-out clears it.
    '''
CREATE TABLE ${DbTables.ridesCache} (
  id TEXT PRIMARY KEY,
  rider_id TEXT NOT NULL,
  driver_id TEXT,
  status TEXT NOT NULL,
  cancel_reason TEXT,
  ride_type TEXT NOT NULL,
  pickup TEXT NOT NULL,
  dropoff TEXT NOT NULL,
  route TEXT NOT NULL,
  base_fare INTEGER NOT NULL,
  distance_charge INTEGER NOT NULL,
  time_charge INTEGER NOT NULL,
  subtotal INTEGER NOT NULL,
  minimum_applied INTEGER NOT NULL,
  fare INTEGER NOT NULL,
  discount INTEGER NOT NULL,
  fare_total INTEGER NOT NULL,
  tip INTEGER NOT NULL DEFAULT 0,
  payment_method TEXT NOT NULL,
  driver_review TEXT,
  requested_at INTEGER NOT NULL,
  arrived_at INTEGER,
  started_at INTEGER,
  completed_at INTEGER,
  cached_at INTEGER NOT NULL
)''',
    'CREATE INDEX idx_rides_cache_rider '
        'ON ${DbTables.ridesCache}(rider_id, requested_at DESC)',
    'CREATE INDEX idx_rides_cache_driver '
        'ON ${DbTables.ridesCache}(driver_id, requested_at DESC)',
  ],
};
