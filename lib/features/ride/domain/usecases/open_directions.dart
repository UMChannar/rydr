import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/external_launcher.dart';
import 'package:rydr/core/usecase/usecase.dart';

/// Opens a maps app with driving directions to the destination.
class OpenDirections implements UseCase<void, Coordinates> {
  const OpenDirections(this._launcher);

  final ExternalLauncher _launcher;

  @override
  Future<Result<void>> call(Coordinates params) async =>
      await _launcher.openDirections(params)
      ? const Ok(null)
      : const Err(UnexpectedFailure("Couldn't open maps."));
}
