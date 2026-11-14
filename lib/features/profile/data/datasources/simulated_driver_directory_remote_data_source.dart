import 'package:rydr/features/profile/data/datasources/driver_directory_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/driver_public_profile_model.dart';

/// Stands in for the public driver cards until the Firebase swap. Six seeded
/// drivers match the ids and ride types of the simulated fleet, so whichever
/// driver is assigned has a card. Every name is fictional.
class SimulatedDriverDirectoryRemoteDataSource
    implements DriverDirectoryRemoteDataSource {
  SimulatedDriverDirectoryRemoteDataSource({
    this.phone,
    this.latency = const Duration(milliseconds: 300),
  });

  /// Given to every driver; null means the card has no phone.
  final String? phone;
  final Duration latency;

  static const List<Map<String, Object?>> _seed = [
    {
      'name': 'Hamza Qureshi',
      'rating': 4.7,
      'rideType': 'bike',
      'vehicle': {
        'make': 'Honda',
        'model': 'CG 125',
        'color': 'red',
        'plate': 'ICT / LEB 4821',
      },
    },
    {
      'name': 'Bilal Raza',
      'rating': 4.9,
      'rideType': 'economy',
      'vehicle': {
        'make': 'Suzuki',
        'model': 'Cultus',
        'color': 'white',
        'plate': 'ICT / AKD 305',
      },
    },
    {
      'name': 'Saad Mirza',
      'rating': 4.6,
      'rideType': 'economy',
      'vehicle': {
        'make': 'Toyota',
        'model': 'Vitz',
        'color': 'silver',
        'plate': 'ICT / BHN 7712',
      },
    },
    {
      'name': 'Faisal Anwar',
      'rating': 4.8,
      'rideType': 'comfort',
      'vehicle': {
        'make': 'Honda',
        'model': 'Civic',
        'color': 'black',
        'plate': 'ICT / LEA 1190',
      },
    },
    {
      'name': 'Usman Tariq',
      'rating': 4.6,
      'rideType': 'bike',
      'vehicle': {
        'make': 'Yamaha',
        'model': 'YBR 125',
        'color': 'blue',
        'plate': 'ICT / BKX 6034',
      },
    },
    {
      'name': 'Adeel Hashmi',
      'rating': 4.8,
      'rideType': 'economy',
      'vehicle': {
        'make': 'Suzuki',
        'model': 'Alto',
        'color': 'grey',
        'plate': 'ICT / AWN 2458',
      },
    },
  ];

  @override
  Future<DriverPublicProfileModel?> getDriver(String id) async {
    await Future<void>.delayed(latency);
    final match = RegExp(r'^sim-driver-([1-6])$').firstMatch(id);
    if (match == null) return null;
    final seed = _seed[int.parse(match.group(1)!) - 1];
    return DriverPublicProfileModel.fromMap(id, {...seed, 'phone': phone});
  }
}
