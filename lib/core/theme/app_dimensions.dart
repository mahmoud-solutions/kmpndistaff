import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract final class AppSpace {
  static double get s4 => 4.w;
  static double get s8 => 8.w;
  static double get s12 => 12.w;
  static double get s16 => 16.w;
  static double get s20 => 20.w;
  static double get s24 => 24.w;
  static double get s32 => 32.w;
  static double get s40 => 40.w;
  static double get s48 => 48.w;
  static double get s56 => 56.w;
  static double get s64 => 64.w;
  static double get screenSide => 16.w;
  static EdgeInsets get screenHorizontal =>
      EdgeInsets.symmetric(horizontal: 16.w);
}

abstract final class Gap {
  static Widget get h4 => SizedBox(height: 4.h);
  static Widget get h8 => SizedBox(height: 8.h);
  static Widget get h12 => SizedBox(height: 12.h);
  static Widget get h16 => SizedBox(height: 16.h);
  static Widget get h20 => SizedBox(height: 20.h);
  static Widget get h24 => SizedBox(height: 24.h);
  static Widget get h32 => SizedBox(height: 32.h);
  static Widget get h64 => SizedBox(height: 64.h);
  static Widget get w4 => SizedBox(width: 4.w);
  static Widget get w8 => SizedBox(width: 8.w);
  static Widget get w12 => SizedBox(width: 12.w);
  static Widget get w16 => SizedBox(width: 16.w);
}

abstract final class AppRadii {
  static double get card => 24.r;
  static double get sheet => 32.r;
  static double get tile => 20.r;
  static const double pill = 999;
  static double get checkbox => 8.r;
  static BorderRadius get cardAll => BorderRadius.circular(card);
  static BorderRadius get sheetAll => BorderRadius.circular(sheet);
  static BorderRadius get tileAll => BorderRadius.circular(tile);
  static BorderRadius get pillAll => BorderRadius.circular(pill);
  static BorderRadius get topSheetBottom => BorderRadius.only(
      bottomLeft: Radius.circular(sheet), bottomRight: Radius.circular(sheet));
}

abstract final class AppSizes {
  static const double designWidth = 393;
  static const double designHeight = 852;
  static double get backRowTop => 6.h;
  static double get contentTopUnderBackRow => 20.h;
  static double get pageHeaderTop => 18.h;
  static double get primaryButton => 56.h;
  static double get cardButton => 48.h;
  static double get rowCard => 76.h;
  static double get roundButton => 44.r;
  static double get smallRoundButton => 36.r;
  static double get chip => 44.h;
  static double get smallPill => 40.h;
  static double get minTapTarget => 44.h;
  static double get documentPill => 36.h;
  static double get statusChip => 32.h;
  static double get field => 56.h;
  static double get noteField => 112.h;
  static double get segmented => 52.h;
  static double get toggleRow => 56.h;
  static double get switchWidth => 52.w;
  static double get switchHeight => 32.h;
  static double get switchKnob => 24.r;
  static double get infoLine => 44.h;
  static double get documentRow => 56.h;
  static double get limeTile => 88.h;
  static double get iconInCircle => 20.sp;
  static double get icon => 24.sp;
  static double get iconSmall => 16.sp;
  static double get iconLarge => 32.sp;
  static double get avatar => 44.r;
  static double get avatarLarge => 72.r;
  static double get heroCircle => 64.r;
  static double get resultHeroCircle => 72.r;
  static double get resultHeroIcon => 40.sp;
  static double get residentPill => 64.h;
  static double get sheetListRow => 64.h;
  static double get countdownRing => 160.r;
  static double get takeoverTop => 60.h;
  static double get takeoverCircle => 96.r;
  static double get takeoverIcon => 48.sp;
  static double get patrolTarget => 160.r;
  static double get patrolInnerRing => 184.r;
  static double get patrolOuterRing => 208.r;
  static double get hairline => 1.r;
  static double get unreadDot => 8.r;
  static double get routeMap => 440.h;
  static double get routePoint => 32.r;
  static double get routePointHalo => 8.r;
  static double get routeLine => 4.r;
  static double get legendMarker => 16.r;
  static double get routeMarkerWidth => 72.w;
  static double get cameraTile => 160.h;
  static double get cameraLive => 440.h;
  static double get chartArea => 160.h;
  static double get chartBarRadius => 8.r;
  static double get timeLeftColumn => 96.w;
  static double get otpBox => 64.r;
  static double get otpCursorWidth => 2.w;
  static double get otpCursorHeight => 28.h;
  static double get fieldRule => 24.h;
  static double get checkbox => 24.r;
  static double get brandMark => 72.r;
  static double get brandIcon => 36.sp;
  static double get spinner => 24.r;
  static double get spinnerStroke => 3.r;
  static double get splashSpinnerBottom => 56.h;
  static double get sheetActionRow => 52.h;
  static double get smallCircle => 40.r;
  static double get notificationTimeColumn => 64.w;
  static double get newBadge => 28.h;
  static double get plateBand => 28.h;
  static double get plateBody => 72.h;
  static double get plateBorder => 2.r;
  static double get countdownStroke => 8.r;
  static double get tabBarHeight => 68.h;
  static double get tabBarBottom => 24.h;
  static double get tabItem => 44.r;
  static double get tabBarBand => 120.h;
  static double get pinnedBottom => 34.h;
  static double get scanHero => 136.h;
  static double get viewfinder => 480.h;
  static double get viewfinderCompact => 440.h;
  static double get photoArea => 200.h;
  static double get chatBubbleMaxWidth => 280.w;
  static double get replyBarInset => 6.w;
  static double get logTimeColumn => 56.w;
  static double get scanFrame => 232.r;
  static double get toastHeight => 56.h;
  static double get toastBottom => 108.h;
  static double get emptyStateWidth => 297.w;
}
