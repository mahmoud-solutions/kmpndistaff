import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.icon,
    this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.keyboardType,
    this.isLeftToRight = false,
    this.inputFormatters,
    this.onChanged,
    this.isReadOnly = false,
    this.onTap,
    this.isOnPage = false,
    this.autofocus = false,
    this.initialValue,
    this.textInputAction,
    this.onSubmitted,
  });

  final String? label;
  final IconData icon;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? error;
  final TextInputType? keyboardType;
  final bool isLeftToRight;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool isReadOnly;
  final VoidCallback? onTap;
  final bool isOnPage;
  final bool autofocus;
  final String? initialValue;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focusNode = FocusNode();
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialValue);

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
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isFocused = _focusNode.hasFocus;
    final hasError = widget.error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!,
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
        ],
        AnimatedContainer(
          duration: AppConstants.pressAnimation,
          height: AppSizes.field,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s20),
          decoration: BoxDecoration(
            color: isFocused
                ? palette.fieldFocused
                : (widget.isOnPage ? palette.card : palette.field),
            borderRadius: AppRadii.pillAll,
            border: Border.all(
                color: isFocused || hasError
                    ? palette.fieldRing
                    : AppColors.transparent,
                width: 2),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: AppSizes.icon, color: palette.iconPlain),
              Gap.w12,
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  readOnly: widget.isReadOnly,
                  onTap: widget.onTap,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  onChanged: widget.onChanged,
                  textInputAction: widget.textInputAction,
                  onSubmitted: widget.onSubmitted,
                  textDirection:
                      widget.isLeftToRight ? TextDirection.ltr : null,
                  style: AppTextStyles.body.tint(palette.text),
                  cursorColor: palette.fieldRing,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.hint,
                    hintStyle: AppTextStyles.body.tint(palette.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError || widget.helper != null) ...[
          Gap.h8,
          Text(
            widget.error ?? widget.helper!,
            style: hasError
                ? AppTextStyles.labelStrong.tint(palette.text)
                : AppTextStyles.secondary.tint(palette.textSecondary),
          ),
        ],
      ],
    );
  }
}
