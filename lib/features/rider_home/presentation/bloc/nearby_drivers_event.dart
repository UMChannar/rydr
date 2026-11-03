import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

sealed class NearbyDriversEvent extends Equatable {
  const NearbyDriversEvent();
}

/// Starts (or restarts) following the drivers around [center].
final class NearbyDriversSubscriptionRequested extends NearbyDriversEvent {
  const NearbyDriversSubscriptionRequested(this.center);

  final Coordinates center;

  @override
  List<Object?> get props => [center];
}
