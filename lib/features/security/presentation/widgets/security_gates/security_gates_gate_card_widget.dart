import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_icon_circle.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../domain/entities/security_gate_entity.dart';

class SecurityGatesGateCardWidget extends StatelessWidget {
  const SecurityGatesGateCardWidget(
      {super.key, required this.gate, this.onCallPressed});

  final SecurityGateEntity gate;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconCircle(icon: AppIcons.doorOpen),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gate.name,
                        style: AppTextStyles.rowTitle.tint(palette.text)),
                    Text(gate.officerName,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                  ],
                ),
              ),
              Gap.w12,
              AppSmallPillButton(
                label: LocaleKeys.commonCall.tr(),
                icon: AppIcons.phone,
                onPressed: onCallPressed ?? () {},
              ),
            ],
          ),
          Gap.h12,
          AppInfoList(
            lines: [
              AppInfoLineData(
                icon: AppIcons.scanLine,
                label: LocaleKeys.securityGatesScanner.tr(),
                value: gate.scannerState,
              ),
              AppInfoLineData(
                icon: AppIcons.logIn,
                label: LocaleKeys.securityGatesEntriesLastHour.tr(),
                value: ltrIsolate('${gate.entriesLastHour}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
