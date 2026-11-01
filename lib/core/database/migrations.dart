/// Schema migrations keyed by version. v1 is an empty baseline; each feature
/// appends the next version (N+1) with its own tables. Never edit a version
/// that has been merged.
const Map<int, List<String>> kMigrations = {1: <String>[]};
