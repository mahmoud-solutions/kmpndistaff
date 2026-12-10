import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../helpers/helper_functions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_round_icon_button.dart';

class AppBackRow extends StatelessWidget {
  const AppBackRow(
      {super.key, required this.title, this.onBack, this.trailingAction});

  final String title;
  final VoidCallback? onBack;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.backRowTop, AppSpace.s16, 0),
      child: SizedBox(
        height: AppSizes.roundButton,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.roundButton + AppSpace.s8),
              child: Text(
                title,
                style: AppTextStyles.navTitle.tint(context.palette.text),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppRoundIconButton(
                icon: backArrowIcon(context),
                semanticLabel: LocaleKeys.commonBack.tr(),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            ),
            if (trailingAction != null)
              Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailingAction),
          ],
        ),
      ),
    );
  }
}
