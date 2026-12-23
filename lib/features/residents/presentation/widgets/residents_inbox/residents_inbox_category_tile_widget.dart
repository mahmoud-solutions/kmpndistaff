import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_pressable.dart';
import '../../../domain/entities/residents_inbox_category_entity.dart';

class ResidentsInboxCategoryTileWidget extends StatelessWidget {
  const ResidentsInboxCategoryTileWidget(
      {super.key, required this.category, this.onPressed});

  final ResidentsInboxCategoryEntity category;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: category.title,
      builder: (context, pressed) => Container(
        padding: EdgeInsets.all(AppSpace.s16),
        decoration: BoxDecoration(
          border: palette.cardBorder, //
          color: pressed ? palette.pressed : palette.card,
          borderRadius: AppRadii.cardAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: AppSizes.avatar,
                  height: AppSizes.avatar,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      border: palette.circleBorder, //
                      color: palette.circle, shape: BoxShape.circle),
                  child: Icon(category.icon,
                      size: AppSizes.icon, color: palette.iconPlain),
                ),
                const Spacer(),
                Text(ltrIsolate('${category.count}'),
                    style: AppTextStyles.bigNumber.tint(palette.text)),
              ],
            ),
            Gap.h12,
            Text(category.title,
                style: AppTextStyles.rowTitle.tint(palette.text),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
