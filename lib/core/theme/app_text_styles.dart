import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const String fontFamily = 'Cairo';

  static TextStyle _style(double size, double lineHeight, FontWeight weight) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size.sp,
        height: lineHeight / size,
        fontWeight: weight,
        color: AppColors.ink,
        leadingDistribution: TextLeadingDistribution.even,
      );

  static TextStyle get countdown => _style(40, 56, FontWeight.w700);
  static TextStyle get display => _style(32, 48, FontWeight.w700);
  static TextStyle get title => _style(24, 36, FontWeight.w700);
  static TextStyle get bigNumber => _style(28, 40, FontWeight.w700);
  static TextStyle get section => _style(20, 32, FontWeight.w600);
  static TextStyle get lead => _style(20, 32, FontWeight.w400);
  static TextStyle get navTitle => _style(18, 28, FontWeight.w600);
  static TextStyle get rowTitle => _style(16, 24, FontWeight.w600);
  static TextStyle get body => _style(16, 28, FontWeight.w400);
  static TextStyle get bodyMedium => _style(16, 24, FontWeight.w500);
  static TextStyle get button => _style(16, 24, FontWeight.w600);
  static TextStyle get label => _style(14, 22, FontWeight.w500);
  static TextStyle get labelStrong => _style(14, 22, FontWeight.w600);
  static TextStyle get secondary => _style(14, 22, FontWeight.w400);
  static TextStyle get plate => _style(32, 40, FontWeight.w700);
  static TextStyle get factNumber => _style(24, 36, FontWeight.w700);
}

extension AppTextStyleColorX on TextStyle {
  TextStyle tint(Color color) => copyWith(color: color);
}
