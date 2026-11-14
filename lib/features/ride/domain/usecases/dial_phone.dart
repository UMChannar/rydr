import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/external_launcher.dart';
import 'package:rydr/core/usecase/usecase.dart';

/// Opens the phone app with the number ready to call.
class DialPhone implements UseCase<void, String> {
  const DialPhone(this._launcher);

  final ExternalLauncher _launcher;

  @override
  Future<Result<void>> call(String params) async => await _launcher.dial(params)
      ? const Ok(null)
      : const Err(UnexpectedFailure("Couldn't open the phone app."));
}
