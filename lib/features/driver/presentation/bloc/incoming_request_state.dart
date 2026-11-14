import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

enum IncomingRequestStatus { idle, watching, failure }

enum IncomingRequestAction { idle, submitting }

/// Why the request on screen went away without the driver deciding.
enum IncomingRequestNotice { unavailable, timedOut }

final class IncomingRequestState extends Equatable {
  const IncomingRequestState({
    this.status = IncomingRequestStatus.idle,
    this.driverId,
    this.query,
    this.open = const [],
    this.current,
    this.secondsLeft = 0,
    this.declinedIds = const {},
    this.action = IncomingRequestAction.idle,
    this.actionFailure,
    this.acceptedRideId,
    this.notice,
    this.noticeId = 0,
    this.failure,
  });

  final IncomingRequestStatus status;
  final String? driverId;
  final OpenRideRequestsQuery? query;

  /// Every open request the feed reports, oldest first.
  final List<Ride> open;

  /// The request on screen; null when there is none.
  final Ride? current;
  final int secondsLeft;

  /// Requests this driver declined; remembered for the bloc's lifetime only.
  final Set<String> declinedIds;
  final IncomingRequestAction action;
  final Failure? actionFailure;

  /// The request this driver accepted, until they go offline.
  final String? acceptedRideId;

  /// The latest [IncomingRequestNotice]. [noticeId] counts them, so the same
  /// notice twice in a row still reaches listeners.
  final IncomingRequestNotice? notice;
  final int noticeId;

  /// The feed's failure.
  final Failure? failure;

  bool get isSubmitting => action == IncomingRequestAction.submitting;

  /// How far the pickup of [current] is from where the driver went online.
  double? get pickupDistanceMeters {
    final ride = current;
    final center = query?.center;
    if (ride == null || center == null) return null;
    return GeoMath.distanceMeters(center, ride.pickup.coordinates);
  }

  /// Omitting [actionFailure] or [failure] clears it. A non-null [notice]
  /// replaces the notice and bumps [noticeId]; [clearCurrent] and
  /// [clearAcceptedRideId] drop those fields.
  IncomingRequestState copyWith({
    IncomingRequestStatus? status,
    String? driverId,
    OpenRideRequestsQuery? query,
    List<Ride>? open,
    Ride? current,
    bool clearCurrent = false,
    int? secondsLeft,
    Set<String>? declinedIds,
    IncomingRequestAction? action,
    Failure? actionFailure,
    String? acceptedRideId,
    bool clearAcceptedRideId = false,
    IncomingRequestNotice? notice,
    Failure? failure,
  }) => IncomingRequestState(
    status: status ?? this.status,
    driverId: driverId ?? this.driverId,
    query: query ?? this.query,
    open: open ?? this.open,
    current: clearCurrent ? null : current ?? this.current,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    declinedIds: declinedIds ?? this.declinedIds,
    action: action ?? this.action,
    actionFailure: actionFailure,
    acceptedRideId: clearAcceptedRideId
        ? null
        : acceptedRideId ?? this.acceptedRideId,
    notice: notice ?? this.notice,
    noticeId: notice == null ? noticeId : noticeId + 1,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    driverId,
    query,
    open,
    current,
    secondsLeft,
    declinedIds,
    action,
    actionFailure,
    acceptedRideId,
    notice,
    noticeId,
    failure,
  ];

  /// Omits ids and trips: they are personal data.
  @override
  String toString() =>
      'IncomingRequestState(${status.name}, open: ${open.length})';
}
