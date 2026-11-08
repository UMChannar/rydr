import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

final class RideQuoteParams extends Equatable {
  const RideQuoteParams({required this.pickup, required this.dropoff});

  final Coordinates pickup;
  final Coordinates dropoff;

  @override
  List<Object?> get props => [pickup, dropoff];
}
