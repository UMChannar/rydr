import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/usecases/call_emergency.dart';
import 'package:rydr/features/ride/domain/usecases/dial_phone.dart';
import 'package:rydr/features/ride/domain/usecases/open_directions.dart';
import 'package:rydr/features/ride/domain/usecases/share_text.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_action_problem.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_state.dart';

/// Opens the phone, share sheet or maps app for the trip screen. A tap while
/// another app is still opening is ignored.
class TripActionsCubit extends Cubit<TripActionsState> {
  TripActionsCubit(
    this._dialPhone,
    this._callEmergency,
    this._shareText,
    this._openDirections,
  ) : super(const TripActionsState());

  final DialPhone _dialPhone;
  final CallEmergency _callEmergency;
  final ShareText _shareText;
  final OpenDirections _openDirections;

  bool _busy = false;

  Future<void> call(String phone) =>
      _run(TripActionProblem.call, () => _dialPhone(phone));

  Future<void> callEmergency() =>
      _run(TripActionProblem.call, () => _callEmergency(const NoParams()));

  Future<void> share(String text) =>
      _run(TripActionProblem.share, () => _shareText(text));

  Future<void> openDirections(Coordinates destination) => _run(
    TripActionProblem.directions,
    () => _openDirections(destination),
  );

  Future<void> _run(
    TripActionProblem problem,
    Future<Result<void>> Function() action,
  ) async {
    if (_busy) return;
    _busy = true;
    try {
      final result = await action();
      if (result is Err<void> && !isClosed) {
        emit(TripActionsState(problem: problem, noticeId: state.noticeId + 1));
      }
    } finally {
      _busy = false;
    }
  }
}
