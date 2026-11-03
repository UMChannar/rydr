import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

sealed class PickOnMapEvent extends Equatable {
  const PickOnMapEvent();
}

/// The map moved so that [center] is now under the pin.
final class PickOnMapCenterChanged extends PickOnMapEvent {
  const PickOnMapCenterChanged(this.center);

  final Coordinates center;

  @override
  List<Object?> get props => [center];
}

final class PickOnMapRetried extends PickOnMapEvent {
  const PickOnMapRetried();

  @override
  List<Object?> get props => [];
}
