import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';

class AppPhoneField extends StatefulWidget {
  const AppPhoneField(
      {super.key,
      required this.label,
      this.controller,
      this.hint,
      this.helper});

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isFocused = _focusNode.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label,
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AnimatedContainer(
          duration: AppConstants.pressAnimation,
          height: AppSizes.field,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s20),
          decoration: BoxDecoration(
            color: isFocused ? palette.fieldFocused : palette.field,
            borderRadius: AppRadii.pillAll,
            border: Border.all(
                color: isFocused ? palette.fieldRing : AppColors.transparent,
                width: 2),
          ),
          child: Row(
            children: [
              Icon(AppIcons.phone,
                  size: AppSizes.icon, color: palette.iconPlain),
              Gap.w12,
              Text(
                LocaleKeys.authCountryCode.tr(),
                textDirection: TextDirection.ltr,
                style: AppTextStyles.body.tint(palette.text),
              ),
              Gap.w12,
              Container(
                  width: AppSizes.hairline,
                  height: AppSizes.fieldRule,
                  color: palette.outline),
              Gap.w12,
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11)
                  ],
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.body.tint(palette.text),
                  cursorColor: palette.fieldRing,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.hint,
                    hintStyle: AppTextStyles.body.tint(palette.textSecondary),
                    hintTextDirection: TextDirection.ltr,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.helper != null) ...[
          Gap.h8,
          Text(widget.helper!,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ],
    );
  }
}
