import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_empty_state.dart';
import '../../../../../core/widgets/app_loading_spinner.dart';

/// What the shift screens show while the shift loads, or when there is no
/// shift to work on (nothing scheduled, already handed over, failed).
class ShiftStatusBody extends StatelessWidget {
  const ShiftStatusBody.loading({super.key})
      : icon = null,
        title = null,
        line = null;

  const ShiftStatusBody.message({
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
      padding: EdgeInsets.only(top: AppSpace.s64 * 2),
      child: Center(
        child: icon == null
            ? const AppLoadingSpinner()
            : AppEmptyState(icon: icon, title: title!, line: line!),
      ),
    );
  }
}
