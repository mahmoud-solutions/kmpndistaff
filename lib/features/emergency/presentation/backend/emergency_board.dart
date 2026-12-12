import 'package:fpdart/fpdart.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/result/result.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/sos_case_entity.dart';
import '../../domain/usecases/get_compound_emergency.dart';
import '../../domain/usecases/get_emergency_cases.dart';

typedef EmergencyBoard = (
  List<SosCaseEntity>,
  CompoundEmergencyEntity?,
  int,
);

ResultFuture<EmergencyBoard> loadEmergencyBoard() =>
    StaffCompound.run((compoundId) async {
      final casesFuture = serviceLocator<GetEmergencyCases>()(
        GetEmergencyCasesParams(compoundId: compoundId, openOnly: true),
      );
      final endedFuture = serviceLocator<GetEmergencyCases>()(
        GetEmergencyCasesParams(compoundId: compoundId, openOnly: false),
      );
      final emergencyFuture =
          serviceLocator<GetCompoundEmergency>()(compoundId);
      final cases = await casesFuture;
      final ended = await endedFuture;
      final emergency = await emergencyFuture;
      final failure = cases.getLeft().toNullable() ??
          ended.getLeft().toNullable() ??
          emergency.getLeft().toNullable();
      if (failure != null) return Left(failure);
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final today = DateTime(now.year, now.month, now.day);
      final yesterdayCount = ended
          .getOrElse((_) => const [])
          .where((sos) =>
              sos.raisedAt != null &&
              !sos.raisedAt!.isBefore(yesterday) &&
              sos.raisedAt!.isBefore(today))
          .length;
      return Right((
        cases.getOrElse((_) => const []),
        emergency.getOrElse((_) => null),
        yesterdayCount,
      ));
    });
