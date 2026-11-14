import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_action_problem.dart';

/// [noticeId] grows with every problem so the same problem twice in a row is
/// still a new state the page can react to.
final class TripActionsState extends Equatable {
  const TripActionsState({this.problem, this.noticeId = 0});

  final TripActionProblem? problem;
  final int noticeId;

  @override
  List<Object?> get props => [problem, noticeId];
}
