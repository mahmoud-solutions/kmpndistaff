import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppAmountTrailing extends StatelessWidget {
  const AppAmountTrailing({super.key, required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.timeLeftColumn,
      child: Text(
        amount,
        textAlign: TextAlign.end,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
        style: AppTextStyles.labelStrong.tint(context.palette.text),
      ),
    );
  }
}
