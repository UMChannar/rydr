import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';

enum PlaceShortcutsStatus { initial, loading, success, failure }

/// Home, Work and recent destinations. An empty list is a normal state, so
/// there is no empty status: unset slots and no recents render themselves.
final class PlaceShortcutsState extends Equatable {
  const PlaceShortcutsState({
    this.status = PlaceShortcutsStatus.initial,
    this.home,
    this.work,
    this.recents = const [],
    this.failure,
  });

  final PlaceShortcutsStatus status;
  final SavedPlace? home;
  final SavedPlace? work;
  final List<Place> recents;
  final Failure? failure;

  /// Omitting [failure] clears it. [clearHome] and [clearWork] empty a slot.
  PlaceShortcutsState copyWith({
    PlaceShortcutsStatus? status,
    SavedPlace? home,
    bool clearHome = false,
    SavedPlace? work,
    bool clearWork = false,
    List<Place>? recents,
    Failure? failure,
  }) => PlaceShortcutsState(
    status: status ?? this.status,
    home: clearHome ? null : (home ?? this.home),
    work: clearWork ? null : (work ?? this.work),
    recents: recents ?? this.recents,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, home, work, recents, failure];
}
