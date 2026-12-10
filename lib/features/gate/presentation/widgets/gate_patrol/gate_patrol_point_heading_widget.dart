import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';

class GatePatrolPointHeadingWidget extends StatelessWidget {
  const GatePatrolPointHeadingWidget(
      {super.key, required this.number, required this.name});

  final int number;
  final String name;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Text(
          LocaleKeys.gatePatrolPointTitle
              .tr(namedArgs: {'number': ltrIsolate('$number'), 'name': name}),
          textAlign: TextAlign.center,
          style: AppTextStyles.title.tint(palette.text),
        ),
        Gap.h4,
        Text(
          LocaleKeys.gatePatrolTapHint.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.tint(palette.textSecondary),
        ),
      ],
    );
  }
}
