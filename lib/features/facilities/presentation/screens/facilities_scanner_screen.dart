import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/facilities_scan_status.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_scanner/facilities_scanner_body.dart';

class FacilitiesScannerScreen extends StatelessWidget {
  const FacilitiesScannerScreen(
      {super.key, this.basePath = FacilitiesRoutes.today});

  final String basePath;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow: AppBackRow(title: LocaleKeys.facilitiesScannerTitle.tr()),
      body: FacilitiesScannerBody(
        onCodeScanned: () => context.push(FacilitiesRoutes.result(
            FacilitiesScanStatus.valid,
            basePath: basePath)),
        onWrongTimePreview: () => context.push(FacilitiesRoutes.result(
            FacilitiesScanStatus.wrongTime,
            basePath: basePath)),
        onSearchPressed: () {},
      ),
    );
  }
}
