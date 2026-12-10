import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppPinnedActions extends StatelessWidget {
  const AppPinnedActions(
      {super.key,
      required this.primary,
      this.secondary,
      this.secondaryEnd,
      this.explanation});

  final Widget primary;
  final Widget? secondary;
  final Widget? secondaryEnd;
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      color: palette.background,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpace.s16,
        AppSpace.s16,
        AppSpace.s16,
        bottomInset > 0 ? bottomInset : AppSizes.pinnedBottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (explanation != null) ...[
            Text(explanation!,
                style: AppTextStyles.secondary.tint(palette.textSecondary),
                textAlign: TextAlign.center),
            Gap.h8,
          ],
          if (secondary != null && secondaryEnd != null) ...[
            Row(
              children: [
                Expanded(child: secondary!),
                Gap.w8,
                Expanded(child: secondaryEnd!),
              ],
            ),
            Gap.h8,
          ] else if (secondary != null) ...[
            secondary!,
            Gap.h8,
          ],
          primary,
        ],
      ),
    );
  }
}
