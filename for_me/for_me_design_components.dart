import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/theme/app_colors.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_card.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_data.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_ltr_text.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';

class DesignComponentsScreen extends StatelessWidget {
  const DesignComponentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.rolePickerComponents.tr()),
      body: const DesignComponentsBody(),
    );
  }
}

class DesignComponentsBody extends StatelessWidget {
  const DesignComponentsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DesignComponentsColorsSectionWidget(),
          DesignComponentsTypographySectionWidget(),
          DesignComponentsButtonsSectionWidget(),
          DesignComponentsInputsSectionWidget(),
          DesignComponentsCardsSectionWidget(),
        ],
      ),
    );
  }
}

class DesignComponentsButtonsSectionWidget extends StatelessWidget {
  const DesignComponentsButtonsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsButtons.tr()),
        AppPrimaryButton(
            label: LocaleKeys.componentsPrimary.tr(),
            icon: AppIcons.logIn,
            onPressed: () {}),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.componentsSecondary.tr(),
            icon: AppIcons.x,
            onPressed: () {}),
        Gap.h8,
        AppPrimaryButton(
            label: LocaleKeys.componentsDisabled.tr(), icon: AppIcons.check),
        Gap.h8,
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            AppSmallPillButton(
                label: LocaleKeys.commonCall.tr(),
                icon: AppIcons.phone,
                onPressed: () {}),
            AppSmallPillButton(
              label: LocaleKeys.commonView.tr(),
              icon: AppIcons.eye,
              isFilled: false,
              onPressed: () {},
            ),
            AppStatusChip(
                icon: AppIcons.clockAlert, label: LocaleKeys.commonLate.tr()),
          ],
        ),
      ],
    );
  }
}

class DesignComponentsCardsSectionWidget extends StatelessWidget {
  const DesignComponentsCardsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsCards.tr()),
        AppListRowCard(
          icon: AppIcons.route,
          title: LocaleKeys.gateMorePatrol.tr(),
          subtitle:
              LocaleKeys.gateMorePatrolLine.tr(namedArgs: {'time': '15:00'}),
          onTap: () {},
        ),
        Gap.h12,
        AppLimeTilePair(
          startTile: AppLimeTile(
              number: '42',
              label: LocaleKeys.gateHomeInsideNow.tr(),
              onTap: () {}),
          endTile: AppLimeTile(
              number: '9',
              label: LocaleKeys.gateHomeExpectedHour.tr(),
              onTap: () {}),
        ),
        Gap.h12,
        AppDarkCard(
          child: AppFactList(
            facts: [
              AppFactData(
                  number: '42', words: LocaleKeys.gateHomeInsideNow.tr()),
              AppFactData(
                  number: '9', words: LocaleKeys.gateHomeExpectedHour.tr()),
            ],
          ),
        ),
      ],
    );
  }
}

class DesignComponentsColorSwatchWidget extends StatelessWidget {
  const DesignComponentsColorSwatchWidget(
      {super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Container(
          width: AppSpace.s56,
          height: AppSpace.s56,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadii.tileAll,
            border: Border.all(color: palette.outline),
          ),
        ),
        Gap.h4,
        AppLtrText(name,
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
      ],
    );
  }
}

class DesignComponentsColorsSectionWidget extends StatelessWidget {
  const DesignComponentsColorsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsColors.tr()),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: const [
            DesignComponentsColorSwatchWidget(
                name: 'Lime', color: AppColors.lime),
            DesignComponentsColorSwatchWidget(
                name: 'Ink', color: AppColors.ink),
            DesignComponentsColorSwatchWidget(
                name: 'Charcoal', color: AppColors.charcoal),
            DesignComponentsColorSwatchWidget(
                name: 'Graphite', color: AppColors.graphite),
            DesignComponentsColorSwatchWidget(
                name: 'Page', color: AppColors.page),
            DesignComponentsColorSwatchWidget(
                name: 'Mist', color: AppColors.mist),
            DesignComponentsColorSwatchWidget(
                name: 'White', color: AppColors.white),
            DesignComponentsColorSwatchWidget(
                name: 'Grey 600', color: AppColors.grey600),
            DesignComponentsColorSwatchWidget(
                name: 'Grey 400', color: AppColors.grey400),
            DesignComponentsColorSwatchWidget(
                name: 'Line', color: AppColors.line),
          ],
        ),
      ],
    );
  }
}

class DesignComponentsInputsSectionWidget extends StatelessWidget {
  const DesignComponentsInputsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsInputs.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: LocaleKeys.componentsFieldLabel.tr(),
                icon: AppIcons.user,
                hint: LocaleKeys.componentsFieldHint.tr(),
              ),
              Gap.h16,
              AppTextField(
                label: LocaleKeys.componentsPhoneLabel.tr(),
                icon: AppIcons.phone,
                isLeftToRight: true,
                error: LocaleKeys.validationPhoneInvalid.tr(),
              ),
              Gap.h8,
              AppSelectableToggleRow(
                title: LocaleKeys.componentsToggleTitle.tr(),
                line: LocaleKeys.componentsToggleLine.tr(),
                initialValue: true,
              ),
            ],
          ),
        ),
        Gap.h12,
        AppSelectionCard(
            icon: AppIcons.circleCheck,
            title: LocaleKeys.componentsSolved.tr(),
            isSelected: true),
        Gap.h8,
        AppSelectionCard(
            icon: AppIcons.circleX,
            title: LocaleKeys.componentsNotSolved.tr(),
            isSelected: false),
      ],
    );
  }
}

class DesignComponentsTypographySectionWidget extends StatelessWidget {
  const DesignComponentsTypographySectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsTypography.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LocaleKeys.componentsSampleDisplay.tr(),
                  style: AppTextStyles.display.tint(palette.text)),
              Text(LocaleKeys.componentsSampleSection.tr(),
                  style: AppTextStyles.section.tint(palette.text)),
              Text(LocaleKeys.componentsSampleBody.tr(),
                  style: AppTextStyles.body.tint(palette.text)),
              Text(
                LocaleKeys.componentsSampleSecondary.tr(),
                style: AppTextStyles.secondary.tint(palette.textSecondary),
              ),
              Text(formatMoney(4800),
                  style: AppTextStyles.body.tint(palette.text)),
              Text(formatTimeRange('06:00', '14:00'),
                  style: AppTextStyles.body.tint(palette.text)),
              Text(formatPhoneEnding('01012345640'),
                  style: AppTextStyles.body.tint(palette.text)),
            ],
          ),
        ),
      ],
    );
  }
}
