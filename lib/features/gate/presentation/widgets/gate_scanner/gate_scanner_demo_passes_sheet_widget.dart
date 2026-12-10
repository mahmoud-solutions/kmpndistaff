import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_sheet_list_row.dart';
import '../../../domain/entities/gate_demo_pass_entity.dart';

class GateScannerDemoPassesSheetWidget extends StatelessWidget {
  const GateScannerDemoPassesSheetWidget(
      {super.key, required this.passes, this.onPassSelected});

  final List<GateDemoPassEntity> passes;
  final ValueChanged<GateDemoPassEntity>? onPassSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.gateScannerDemoTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(LocaleKeys.gateScannerDemoLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h12,
        for (final pass in passes)
          AppSheetListRow(
            letter: pass.letter,
            title: pass.name,
            subtitle: pass.line,
            onTap: onPassSelected == null ? null : () => onPassSelected!(pass),
          ),
      ],
    );
  }
}
