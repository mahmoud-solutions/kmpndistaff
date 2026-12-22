import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/entities/residents_backend_entities.dart';
import '../../../domain/usecases/get_unit_active_suspension_use_case.dart';
import '../../../domain/usecases/lift_unit_suspension.dart';
import '../../../domain/usecases/suspend_unit.dart';
import '../../manger/cubits/residents_unit_suspension_cubit/residents_unit_suspension_cubit.dart';
import 'residents_unit_suspension_screen.dart';

class ResidentsUnitSuspensionPage extends StatelessWidget {
  const ResidentsUnitSuspensionPage(
      {super.key, required this.unitId, this.unitRow});

  final int unitId;
  final UnitRowEntity? unitRow;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResidentsUnitSuspensionCubit(
        serviceLocator<GetUnitActiveSuspensionUseCase>(),
        serviceLocator<SuspendUnit>(),
        serviceLocator<LiftUnitSuspension>(),
        unitId: unitId,
        today: DateUtils.dateOnly(DateTime.now()),
      )..getActiveSuspension(),
      child: ResidentsUnitSuspensionScreen(unitId: unitId, unitRow: unitRow),
    );
  }
}
