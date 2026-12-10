import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/residents_rule_entity.dart';

class ResidentsRulesBody extends StatelessWidget {
  const ResidentsRulesBody(
      {super.key, required this.rules, this.onRulePressed});

  final List<ResidentsRuleEntity> rules;
  final ValueChanged<ResidentsRuleEntity>? onRulePressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.residentsRulesAppliesTo.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary),
          ),
          Gap.h12,
          AppSpacedColumn(
            children: [
              for (final rule in rules)
                AppListRowCard(
                  icon: rule.icon,
                  title: rule.title,
                  subtitle: rule.line,
                  onTap:
                      onRulePressed == null ? null : () => onRulePressed!(rule),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
