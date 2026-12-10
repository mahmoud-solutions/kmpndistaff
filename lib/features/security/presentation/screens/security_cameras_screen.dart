import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_camera_entity.dart';
import '../security_routes.dart';
import '../widgets/security_cameras/security_cameras_body.dart';

class SecurityCamerasScreen extends StatelessWidget {
  const SecurityCamerasScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.securityCamerasFilterGates.tr(),
        LocaleKeys.securityCamerasFilterClub.tr(),
        LocaleKeys.securityCamerasFilterGarages.tr(),
      ];

  List<SecurityCameraEntity> get _cameras => [
        SecurityCameraEntity(
          id: 'main-gate',
          name: LocaleKeys.securitySampleMainGateEntrance.tr(),
          state: LocaleKeys.securityCamerasWorking.tr(),
          isLive: true,
        ),
        SecurityCameraEntity(
          id: 'gate-2',
          name: LocaleKeys.securitySampleGate2Parking.tr(),
          state: LocaleKeys.securityCamerasStoppedSince
              .tr(namedArgs: {'time': formatClock('03:10')}),
          isLive: false,
        ),
        SecurityCameraEntity(
          id: 'service-gate',
          name: LocaleKeys.securitySampleMapServiceGate.tr(),
          state: LocaleKeys.securityCamerasWorking.tr(),
          isLive: true,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityCamerasTitle.tr()),
      body: SecurityCamerasBody(
        filters: _filters,
        stoppedCameraName: LocaleKeys.securitySampleMapGate2.tr(),
        stoppedSince: '03:10',
        cameras: _cameras,
        onOpenPressed: (camera) =>
            context.push(SecurityRoutes.cameraLive(camera.id)),
      ),
    );
  }
}
