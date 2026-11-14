import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';

sealed class IncomingRequestEvent extends Equatable {
  const IncomingRequestEvent();

  @override
  List<Object?> get props => [];
}

/// Starting and stopping the feed run in one restartable handler, so stopping
/// cancels the feed that watching started.
sealed class IncomingRequestFeedEvent extends IncomingRequestEvent {
  const IncomingRequestFeedEvent();
}

/// The driver went online: follow the open requests around them.
final class IncomingRequestsWatched extends IncomingRequestFeedEvent {
  const IncomingRequestsWatched(this.query, this.driverId);

  final OpenRideRequestsQuery query;
  final String driverId;

  @override
  List<Object?> get props => [query, driverId];

  @override
  String toString() => 'IncomingRequestsWatched(redacted)';
}

/// The driver went offline.
final class IncomingRequestsStopped extends IncomingRequestFeedEvent {
  const IncomingRequestsStopped();
}

/// A request was put in front of the driver: run its 15 second countdown.
final class IncomingRequestCountdownStarted extends IncomingRequestEvent {
  const IncomingRequestCountdownStarted(this.rideId);

  final String rideId;

  @override
  List<Object?> get props => [rideId];

  @override
  String toString() => 'IncomingRequestCountdownStarted(redacted)';
}

/// The driver tapped Accept on [rideId]. It is ignored when that ride is no
/// longer the one on screen.
final class IncomingRequestAccepted extends IncomingRequestEvent {
  const IncomingRequestAccepted({required this.rideId});

  final String rideId;

  @override
  List<Object?> get props => [rideId];

  @override
  String toString() => 'IncomingRequestAccepted(redacted)';
}

/// The driver declined, or the countdown ran out ([timedOut]). A [rideId]
/// ignores the event when that ride is no longer the one on screen.
final class IncomingRequestDeclined extends IncomingRequestEvent {
  const IncomingRequestDeclined({this.timedOut = false, this.rideId});

  final bool timedOut;
  final String? rideId;

  @override
  List<Object?> get props => [timedOut, rideId];

  @override
  String toString() => 'IncomingRequestDeclined(timedOut: $timedOut)';
}

/// The driver left the trip screen: the accepted ride is over, so the next
/// open request can be shown.
final class IncomingRequestTripEnded extends IncomingRequestEvent {
  const IncomingRequestTripEnded();
}
