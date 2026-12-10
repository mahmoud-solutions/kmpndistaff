import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_sheet_action_row.dart';
import '../../../domain/entities/gate_demo_event_entity.dart';

class GateHomeDemoPanelSheetWidget extends StatelessWidget {
  const GateHomeDemoPanelSheetWidget(
      {super.key, required this.events, this.onEventSelected});

  final List<GateDemoEventEntity> events;
  final ValueChanged<int>? onEventSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.demoTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(LocaleKeys.demoLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h12,
        for (var i = 0; i < events.length; i++)
          AppSheetActionRow(
            icon: events[i].icon,
            label: events[i].label,
            onTap: onEventSelected == null ? null : () => onEventSelected!(i),
          ),
      ],
    );
  }
}
