import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_icon_circle.dart';
import '../../../domain/entities/shift_handover_item_entity.dart';

class ShiftEndItemsCardWidget extends StatelessWidget {
  const ShiftEndItemsCardWidget({super.key, required this.items});

  final List<ShiftHandoverItemEntity> items;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Gap.h12,
            Row(
              children: [
                AppIconCircle(icon: items[i].icon),
                Gap.w12,
                Expanded(
                    child: Text(items[i].text,
                        style: AppTextStyles.body.tint(palette.text))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
