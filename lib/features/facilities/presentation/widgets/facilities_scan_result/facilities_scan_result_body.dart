import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_result_hero.dart';

class FacilitiesScanResultBody extends StatelessWidget {
  const FacilitiesScanResultBody({
    super.key,
    required this.isValid,
    required this.title,
    required this.line,
    required this.facts,
    this.note,
  });

  final bool isValid;
  final String title;
  final String line;
  final List<AppInfoLineData> facts;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppResultHero(isAllowed: isValid, title: title, line: line),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
          if (note != null) ...[
            Gap.h12,
            Text(
              note!,
              textAlign: TextAlign.center,
              style:
                  AppTextStyles.secondary.tint(context.palette.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
