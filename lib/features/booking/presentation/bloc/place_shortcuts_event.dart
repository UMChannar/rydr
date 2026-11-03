import 'package:equatable/equatable.dart';

sealed class PlaceShortcutsEvent extends Equatable {
  const PlaceShortcutsEvent();
}

final class PlaceShortcutsSubscriptionRequested extends PlaceShortcutsEvent {
  const PlaceShortcutsSubscriptionRequested();

  @override
  List<Object?> get props => [];
}
