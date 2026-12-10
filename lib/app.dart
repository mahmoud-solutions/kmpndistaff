import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_env.dart';
import 'core/constants/app_constants.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_dimensions.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_theme_controller.dart';
import 'features/auth/presentation/cubit/staff_session_cubit.dart';
import 'features/shift/presentation/cubit/my_shift_cubit.dart';

class KmpndiStaffApp extends StatefulWidget {
  const KmpndiStaffApp({super.key});

  @override
  State<KmpndiStaffApp> createState() => _KmpndiStaffAppState();
}

class _KmpndiStaffAppState extends State<KmpndiStaffApp> {
  late final GoRouter _router = buildAppRouter();

  /// An admin's permission change applies at once, and a shift may end
  /// while the app is in the background, so both are read again whenever
  /// the app comes back to the foreground.
  AppLifecycleListener? _refreshOnResume;

  @override
  void initState() {
    super.initState();
    if (AppEnv.hasBackend) {
      _refreshOnResume = AppLifecycleListener(
        onResume: () {
          serviceLocator<StaffSessionCubit>().refreshMyCapabilities();
          serviceLocator<MyShiftCubit>().refreshMyCurrentShift();
        },
      );
    }
  }

  @override
  void dispose() {
    _refreshOnResume?.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(AppSizes.designWidth, AppSizes.designHeight),
      minTextAdapt: true,
      builder: (context, child) => ValueListenableBuilder<ThemeMode>(
        valueListenable: AppThemeController.instance,
        builder: (context, themeMode, child) => MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          routerConfig: _router,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
        ),
      ),
    );
  }
}
