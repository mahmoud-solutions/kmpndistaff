import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/security_handover_entity.dart';

class SecurityHandoversListWidget extends StatelessWidget {
  const SecurityHandoversListWidget(
      {super.key, required this.handovers, this.onHandoverPressed});

  final List<SecurityHandoverEntity> handovers;
  final ValueChanged<SecurityHandoverEntity>? onHandoverPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final handover in handovers)
          AppListRowCard(
            letter: handover.letter,
            title: LocaleKeys.securityHandoversFromTo.tr(
                namedArgs: {'from': handover.fromName, 'to': handover.toName}),
            subtitle: handover.line,
            trailing: AppRowTimeTrailing(
              time: handover.time,
              chipIcon: handover.isUnread ? AppIcons.eyeOff : null,
              chipLabel: handover.isUnread
                  ? LocaleKeys.securityHandoversUnread.tr()
                  : null,
            ),
            onTap: onHandoverPressed == null
                ? () {}
                : () => onHandoverPressed!(handover),
          ),
      ],
    );
  }
}
