import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppNoteField extends StatefulWidget {
  const AppNoteField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.isOnCard = false,
    this.initialValue,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool isOnCard;
  final String? initialValue;

  @override
  State<AppNoteField> createState() => _AppNoteFieldState();
}

class _AppNoteFieldState extends State<AppNoteField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label,
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        Container(
          height: AppSizes.noteField,
          padding: EdgeInsets.all(AppSpace.s16),
          decoration: BoxDecoration(
            color: widget.isOnCard ? palette.field : palette.card,
            borderRadius: AppRadii.tileAll,
          ),
          child: TextField(
            controller: _controller,
            maxLines: null,
            expands: true,
            style: AppTextStyles.body.tint(palette.text),
            cursorColor: palette.fieldRing,
            decoration: InputDecoration.collapsed(
              hintText: widget.hint,
              hintStyle: AppTextStyles.body.tint(palette.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
