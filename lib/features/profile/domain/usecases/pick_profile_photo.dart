import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/photo_picker.dart';
import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/app_logger.dart';

/// Asks the user for a photo. Ok(null) means they cancelled.
class PickProfilePhoto implements UseCase<String?, PhotoSource> {
  const PickProfilePhoto(this._picker, this._logger);

  final PhotoPicker _picker;
  final AppLogger _logger;

  @override
  Future<Result<String?>> call(PhotoSource params) =>
      guard(() => _picker.pick(params), logger: _logger);
}
