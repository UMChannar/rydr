import 'package:flutter/material.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// The icon of a ride type on the options list.
extension RideTypeIcon on RideType {
  IconData get icon => switch (this) {
    RideType.bike => Icons.two_wheeler,
    RideType.economy => Icons.directions_car,
    RideType.comfort => Icons.airline_seat_recline_extra,
  };
}
