import 'package:rydr/core/services/share_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:share_plus/share_plus.dart';

typedef ShareFn = Future<ShareResult> Function(ShareParams params);

/// The only place that talks to the share_plus plugin. A dismissed share sheet
/// is the user's choice, not an error, so every returned status counts as
/// success; only an exception means the sheet could not open.
class SharePlusShareService implements ShareService {
  SharePlusShareService({required this._logger, ShareFn? share})
    : _share = share ?? SharePlus.instance.share;

  final AppLogger _logger;
  final ShareFn _share;

  @override
  Future<bool> shareText(String text) async {
    try {
      await _share(ShareParams(text: text));
      return true;
    } catch (e) {
      _logger.warning('Share failed: ${e.runtimeType}');
      return false;
    }
  }
}
