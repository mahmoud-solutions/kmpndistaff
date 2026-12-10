import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/otp/otp_body.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, required this.role});

  final StaffRole role;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.authOtpTitle.tr()),
      body: OtpBody(
        phone: '01055128840',
        resendSeconds: 59,
        onEditNumberPressed: () => context.pop(),
        onConfirmPressed: () => context.go(AppRoutes.shiftStartFor(role)),
      ),
    );
  }
}
