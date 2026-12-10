import 'dart:async';

import 'package:flutter/foundation.dart';

/// Tells GoRouter to re-run its redirect whenever [sessionChanges] emits
/// (sign-in, sign-out, session expired).
class SessionRefreshListenable extends ChangeNotifier {
  SessionRefreshListenable(Stream<void> sessionChanges) {
    _subscription = sessionChanges.listen((_) => notifyListeners());
  }

  late final StreamSubscription<void> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
