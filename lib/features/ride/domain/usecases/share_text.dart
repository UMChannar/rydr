import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/share_service.dart';
import 'package:rydr/core/usecase/usecase.dart';

/// Opens the share sheet with the given text.
class ShareText implements UseCase<void, String> {
  const ShareText(this._service);

  final ShareService _service;

  @override
  Future<Result<void>> call(String params) async =>
      await _service.shareText(params)
      ? const Ok(null)
      : const Err(UnexpectedFailure("Couldn't open sharing."));
}
