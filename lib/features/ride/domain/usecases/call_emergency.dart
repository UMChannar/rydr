import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/external_launcher.dart';
import 'package:rydr/core/usecase/usecase.dart';

/// Opens the phone app with the emergency number ready to call.
class CallEmergency implements UseCase<void, NoParams> {
  const CallEmergency(this._launcher);

  final ExternalLauncher _launcher;

  @override
  Future<Result<void>> call(NoParams params) async =>
      await _launcher.dial(AppConstants.emergencyNumber)
      ? const Ok(null)
      : const Err(UnexpectedFailure("Couldn't open the phone app."));
}
