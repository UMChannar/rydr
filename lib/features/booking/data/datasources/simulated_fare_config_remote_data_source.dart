import 'package:rydr/features/booking/data/datasources/fare_config_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/fare_config_model.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';

/// Stands in for the Firestore `config/fares` document until the Firebase
/// swap: serves the default rates after a short delay.
class SimulatedFareConfigRemoteDataSource
    implements FareConfigRemoteDataSource {
  const SimulatedFareConfigRemoteDataSource({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<FareConfigModel> fetch() async {
    await Future<void>.delayed(latency);
    return FareConfigModel.fromEntity(FareConfig.defaults);
  }
}
