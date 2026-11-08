import 'dart:async';

import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_local_data_source.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_remote_data_source.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/repositories/fare_config_repository.dart';

/// Cache-first: the in-memory copy, else SQLite (refreshed in the
/// background), else the remote config. If nothing answers, the default
/// rates are served, so this never returns an [Err].
class FareConfigRepositoryImpl implements FareConfigRepository {
  FareConfigRepositoryImpl({
    required this._local,
    required this._remote,
    required this._logger,
  });

  final FareConfigLocalDataSource _local;
  final FareConfigRemoteDataSource _remote;
  final AppLogger _logger;

  FareConfig? _memory;
  Future<void>? _refreshing;

  @override
  Future<Result<FareConfig>> getFareConfig() async {
    final memory = _memory;
    if (memory != null) return Ok(memory);

    final cached = await _readLocal();
    if (cached != null) {
      _memory = cached;
      unawaited(_refresh());
      return Ok(cached);
    }
    try {
      final fresh = await _fetchAndStore();
      return Ok(fresh);
    } catch (e, st) {
      _logFailure('Fare config unavailable, using defaults', e, st);
      return Ok(FareConfig.defaults);
    }
  }

  Future<FareConfig?> _readLocal() async {
    try {
      return (await _local.read())?.toEntity();
    } catch (e, st) {
      _logFailure('Fare config cache unreadable', e, st);
      return null;
    }
  }

  Future<void> _refresh() => _refreshing ??= () async {
    try {
      await _fetchAndStore();
    } catch (e, st) {
      _logFailure('Fare config refresh failed', e, st);
    } finally {
      _refreshing = null;
    }
  }();

  Future<FareConfig> _fetchAndStore() async {
    final model = await _remote.fetch();
    final config = model.toEntity();
    _memory = config;
    try {
      await _local.save(model);
    } catch (e, st) {
      _logFailure('Fare config cache write failed', e, st);
    }
    return config;
  }

  void _logFailure(String message, Object error, StackTrace stackTrace) =>
      logFailure(_logger, message, error, stackTrace, asWarning: true);
}
