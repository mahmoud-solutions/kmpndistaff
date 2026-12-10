import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/break_type_entity.dart';
import 'break_time_cover_card_widget.dart';
import 'break_time_types_list_widget.dart';

class BreakTimeBody extends StatelessWidget {
  const BreakTimeBody({
    super.key,
    required this.types,
    required this.selectedIndex,
    this.coverLetter,
    this.coverName,
    this.onSelected,
    this.heading,
    this.line,
  });

  final List<BreakTypeEntity> types;
  final int selectedIndex;

  /// The cover card is hidden when the cover is not known.
  final String? coverLetter;
  final String? coverName;
  final ValueChanged<int>? onSelected;

  /// Defaults to «اختر نوع الاستراحة» and its line.
  final String? heading;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading ?? LocaleKeys.breakTimeHeading.tr(),
              style: AppTextStyles.title.tint(palette.text)),
          Gap.h4,
          Text(line ?? LocaleKeys.breakTimeLine.tr(),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          Gap.h16,
          BreakTimeTypesListWidget(
              types: types,
              selectedIndex: selectedIndex,
              onSelected: onSelected),
          if (coverLetter != null && coverName != null) ...[
            Gap.h12,
            BreakTimeCoverCardWidget(
                coverLetter: coverLetter!, coverName: coverName!),
          ],
        ],
      ),
    );
  }
}
