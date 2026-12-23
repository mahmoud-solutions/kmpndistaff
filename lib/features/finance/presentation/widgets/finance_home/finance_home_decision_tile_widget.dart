import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_pressable.dart';
import '../../../domain/entities/finance_decision_entity.dart';

class FinanceHomeDecisionTileWidget extends StatelessWidget {
  const FinanceHomeDecisionTileWidget(
      {super.key, required this.decision, this.onPressed});

  final FinanceDecisionEntity decision;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: decision.title,
      builder: (context, pressed) => Container(
        padding: EdgeInsets.all(AppSpace.s12),
        decoration: BoxDecoration(
          border: palette.cardBorder,
          color: pressed ? palette.pressed : palette.card,
          borderRadius: AppRadii.cardAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSizes.avatar,
              height: AppSizes.avatar,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  border: palette.circleBorder,
                  color: palette.circle,
                  shape: BoxShape.circle),
              child: Icon(decision.icon,
                  size: AppSizes.icon, color: palette.iconPlain),
            ),
            Gap.h12,
            Text(ltrIsolate('${decision.count}'),
                style: AppTextStyles.bigNumber.tint(palette.text)),
            Text(decision.title,
                style: AppTextStyles.label.tint(palette.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
