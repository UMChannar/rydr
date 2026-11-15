import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:sqflite/sqflite.dart';

/// Deletes every user-scoped table in one batch. Called on sign-out, because
/// those tables belong to whoever was signed in: they either have no uid
/// column, or (like `rides_cache`) hold rows for several users on the device.
class UserDataCleaner {
  const UserDataCleaner(this._db, this._notifier);

  final Database _db;
  final DbChangeNotifier _notifier;

  Future<void> clearUserTables() async {
    try {
      final batch = _db.batch();
      for (final table in DbTables.userScoped) {
        batch.delete(table);
      }
      await batch.commit(noResult: true);
    } catch (_) {
      throw const CacheException('Could not clear user tables');
    }
    DbTables.userScoped.forEach(_notifier.notify);
  }
}
