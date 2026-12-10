import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/login/login_body.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.role});

  final StaffRole role;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.authLoginTitle.tr()),
      body: LoginBody(
        role: role,
        onSendCodePressed: () => context.push(AppRoutes.otpFor(role)),
        onFaceIdPressed: () => context.go(AppRoutes.shiftStartFor(role)),
      ),
    );
  }
}
