import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../shift/presentation/cubit/my_shift_cubit.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../widgets/gate_more/gate_more_body.dart';

class GateMoreScreen extends StatelessWidget {
  const GateMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: AppEnv.hasBackend
          ? GateMoreBody(
              shiftEndTime: switch (
                  serviceLocator<MyShiftCubit>().state.shift?.endsAt) {
                final endsAt? => clockOf(endsAt),
                null => '--:--',
              },
            )
          : GateMoreBody(
              nextPatrolTime: '15:00',
              coverName: LocaleKeys.gateSampleCoverName.tr(),
              nextShiftName: LocaleKeys.gateSampleNextShiftName.tr(),
              shiftEndTime: '14:00',
            ),
    );
  }
}
