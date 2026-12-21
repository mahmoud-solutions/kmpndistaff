import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/constants/app_constants.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_colors.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/widgets/app_brand_mark.dart';
import 'package:kmpndi_staff/core/widgets/app_loading_spinner.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      isScrollable: false,
      body: SplashBody(
        onFinished: () => AppEnv.hasBackend
            ? StaffEntryNavigation.continueAfterSplash(context)
            : context.go(AppRoutes.rolePicker),
      ),
    );
  }
}

class SplashBody extends StatelessWidget {
  const SplashBody({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    return SplashRedirectWidget(
      delay: AppConstants.splashDuration,
      onFinished: onFinished,
      child: Stack(
        children: [
          const Center(child: SplashBrandWidget()),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: AppSizes.splashSpinnerBottom +
                MediaQuery.paddingOf(context).bottom,
            child: const Center(child: AppLoadingSpinner()),
          ),
        ],
      ),
    );
  }
}

class SplashBrandWidget extends StatelessWidget {
  const SplashBrandWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppBrandMark(),
        Gap.h16,
        Text(LocaleKeys.authWordmark.tr(),
            style: AppTextStyles.display.tint(AppColors.white)),
        Gap.h4,
        Text(LocaleKeys.authTagline.tr(),
            style: AppTextStyles.body.tint(AppColors.grey400)),
      ],
    );
  }
}

class SplashRedirectWidget extends StatefulWidget {
  const SplashRedirectWidget(
      {super.key, required this.delay, required this.child, this.onFinished});

  final Duration delay;
  final Widget child;
  final VoidCallback? onFinished;

  @override
  State<SplashRedirectWidget> createState() => _SplashRedirectWidgetState();
}

class _SplashRedirectWidgetState extends State<SplashRedirectWidget> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () => widget.onFinished?.call());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
