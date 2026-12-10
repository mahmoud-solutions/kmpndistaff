import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/navigation/staff_entry_navigation.dart';
import '../widgets/splash/splash_body.dart';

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
