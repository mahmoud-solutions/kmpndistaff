import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_floating_sheet_frame.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_text_field.dart';

/// «إدخال الرمز يدويًا»: the officer types the code printed on the pass.
class GateManualCodeSheetWidget extends StatefulWidget {
  const GateManualCodeSheetWidget({super.key, required this.onCodeSubmitted});

  final ValueChanged<String> onCodeSubmitted;

  @override
  State<GateManualCodeSheetWidget> createState() =>
      _GateManualCodeSheetWidgetState();
}

class _GateManualCodeSheetWidgetState extends State<GateManualCodeSheetWidget> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    widget.onCodeSubmitted(code);
  }

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gateScannerManualEntry.tr(),
              style: AppTextStyles.title.tint(context.palette.text)),
          Gap.h16,
          AppTextField(
            label: LocaleKeys.gateBackendCodeLabel.tr(),
            hint: LocaleKeys.gateBackendCodeHint.tr(),
            icon: AppIcons.keyboard,
            controller: _codeController,
            isLeftToRight: true,
            autofocus: true,
          ),
          Gap.h16,
          AppPrimaryButton(
            label: LocaleKeys.gateBackendCheckCode.tr(),
            icon: AppIcons.search,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
