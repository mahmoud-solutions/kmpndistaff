import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../security_routes.dart';
import '../widgets/security_camera_live/security_camera_live_body.dart';

class SecurityCameraLiveScreen extends StatelessWidget {
  const SecurityCameraLiveScreen({super.key, required this.cameraId});

  final String cameraId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow:
          AppBackRow(title: LocaleKeys.securitySampleMainGateEntrance.tr()),
      body: const SecurityCameraLiveBody(keptDays: 30),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.securityCamerasSaveSnapshot.tr(),
          icon: AppIcons.camera,
          onPressed: () {},
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.securityCamerasRequestRecording.tr(),
          icon: AppIcons.film,
          onPressed: () => context.push(SecurityRoutes.recordingRequest),
        ),
      ),
    );
  }
}
