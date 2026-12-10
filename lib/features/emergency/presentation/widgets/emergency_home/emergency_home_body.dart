import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_action_card.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import 'emergency_home_top_sheet_widget.dart';

class EmergencyHomeBody extends StatelessWidget {
  const EmergencyHomeBody({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openCasesCount,
    required this.yesterdayCasesCount,
    required this.caseTitle,
    required this.caseLine,
    required this.caseSince,
    this.onOpenCasesPressed,
    this.onCasePressed,
    this.onDeclarePressed,
    this.hasOpenCase = true,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openCasesCount;
  final int yesterdayCasesCount;
  final String caseTitle;
  final String caseLine;
  final String caseSince;
  final VoidCallback? onOpenCasesPressed;
  final VoidCallback? onCasePressed;
  final VoidCallback? onDeclarePressed;

  /// False hides the «يحتاج قرارك» card (no open case).
  final bool hasOpenCase;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmergencyHomeTopSheetWidget(
          staffName: staffName,
          roleName: roleName,
          postName: postName,
          openCasesCount: openCasesCount,
          yesterdayCasesCount: yesterdayCasesCount,
          onOpenCasesPressed: onOpenCasesPressed,
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasOpenCase) ...[
                AppSectionHeader(
                    title: LocaleKeys.securityHomeNeedsDecision.tr()),
                AppActionCard(
                  chipIcon: AppIcons.clock,
                  chipLabel: caseSince,
                  title: caseTitle,
                  line: caseLine,
                  buttonLabel: LocaleKeys.emergencyHomeOpenCaseButton.tr(),
                  onPressed: onCasePressed,
                ),
                Gap.h12,
              ] else
                Gap.h24,
              AppListRowCard(
                icon: AppIcons.siren,
                title: LocaleKeys.emergencyHomeDeclare.tr(),
                subtitle: LocaleKeys.emergencyHomeDeclareLine.tr(),
                onTap: onDeclarePressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
