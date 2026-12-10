import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';

class AdminLogTimeWidget extends StatelessWidget {
  const AdminLogTimeWidget({super.key, required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.logTimeColumn,
      child: Text(
        time,
        textAlign: TextAlign.end,
        maxLines: 1,
        softWrap: false,
        style: AppTextStyles.secondary.tint(context.palette.textSecondary),
      ),
    );
  }
}
