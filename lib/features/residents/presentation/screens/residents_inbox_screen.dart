import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../helpers/residents_helpers.dart'; //
import '../residents_routes.dart';
import '../widgets/residents_inbox/residents_inbox_body.dart';

class ResidentsInboxScreen extends StatelessWidget {
  const ResidentsInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: ResidentsInboxBody(
        staffName: LocaleKeys.rolesResidentsStaff.tr(),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesResidentsTitle.tr(),
            'post': LocaleKeys.rolesResidentsPost.tr()
          },
        ),
        toReviewCount: 2,
        openComplaintsCount: 5,
        categories: getResidentsInboxCategories(const []), //
        onOpenComplaintsPressed: () => context.go(ResidentsRoutes.complaints),
      ),
    );
  }
}
