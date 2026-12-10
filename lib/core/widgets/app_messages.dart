import 'package:flutter/material.dart';

import '../errors/failure_message.dart';
import '../errors/failures.dart';

/// Short messages at the bottom of the screen.
extension AppMessagesX on BuildContext {
  void showAppMessage(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// The failure's text in the app's language.
  void showFailureMessage(Failure failure) =>
      showAppMessage(failure.toLocalizedMessage());
}
