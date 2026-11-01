import 'dart:async';

import 'package:flutter/foundation.dart';

/// Re-runs router redirects whenever [stream] emits. The auth branch passes
/// `authCubit.stream`.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
