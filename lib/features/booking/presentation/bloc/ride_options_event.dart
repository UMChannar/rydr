import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

sealed class RideOptionsEvent extends Equatable {
  const RideOptionsEvent();

  @override
  List<Object?> get props => [];
}

/// The trip draft changed. [pickupFollowsGps] is true while the pickup is the
/// rider's own position, which moves with every fix.
final class RideOptionsTripChanged extends RideOptionsEvent {
  const RideOptionsTripChanged({
    required this.pickup,
    required this.dropoff,
    required this.pickupFollowsGps,
  });

  final Coordinates? pickup;
  final Coordinates? dropoff;
  final bool pickupFollowsGps;

  @override
  List<Object?> get props => [pickup, dropoff, pickupFollowsGps];
}

final class RideOptionsRetried extends RideOptionsEvent {
  const RideOptionsRetried();
}

final class RideOptionsTypeSelected extends RideOptionsEvent {
  const RideOptionsTypeSelected(this.type);

  final RideType type;

  @override
  List<Object?> get props => [type];
}

/// Internal: the answer to quote request [requestId]. Sent by the bloc
/// itself, never by the UI.
final class RideOptionsQuoteReceived extends RideOptionsEvent {
  const RideOptionsQuoteReceived(this.requestId, this.result);

  final int requestId;
  final Result<RideQuote?> result;

  @override
  List<Object?> get props => [requestId, result];
}
