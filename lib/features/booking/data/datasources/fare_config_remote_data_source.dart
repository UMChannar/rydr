import 'package:rydr/features/booking/data/models/fare_config_model.dart';

abstract interface class FareConfigRemoteDataSource {
  /// Throws [NetworkException] or [ServerException].
  Future<FareConfigModel> fetch();
}
