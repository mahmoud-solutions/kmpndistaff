import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppPlateHalf extends StatelessWidget {
  const AppPlateHalf({
    super.key,
    required this.textDirection,
    this.value,
    this.hint,
    this.controller,
    this.keyboardType,
  });

  final TextDirection textDirection;
  final String? value;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.plate.tint(AppColors.ink);
    return Center(
      child: controller == null
          ? Text(value ?? '',
              style: style,
              textDirection: textDirection,
              maxLines: 1,
              softWrap: false)
          : TextField(
              controller: controller,
              keyboardType: keyboardType,
              textAlign: TextAlign.center,
              textDirection: textDirection,
              style: style,
              cursorColor: AppColors.ink,
              decoration: InputDecoration.collapsed(
                hintText: hint,
                hintStyle: AppTextStyles.plate.tint(AppColors.grey400),
              ),
            ),
    );
  }
}
