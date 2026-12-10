import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_empty_state.dart';
import 'app_loading_spinner.dart';

/// A spinner, or an empty-state message, placed under a screen's header.
class AppStatusBody extends StatelessWidget {
  const AppStatusBody.loading({super.key})
      : icon = null,
        title = null,
        line = null;

  const AppStatusBody.message({
    super.key,
    required IconData this.icon,
    required String this.title,
    required String this.line,
  });

  final IconData? icon;
  final String? title;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: AppSpace.s64, horizontal: AppSpace.s16),
      child: Center(
        child: icon == null
            ? const AppLoadingSpinner()
            : AppEmptyState(icon: icon, title: title!, line: line!),
      ),
    );
  }
}
