import 'package:fpdart/fpdart.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/result/result.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/sos_case_entity.dart';
import '../../domain/usecases/get_compound_emergency.dart';
import '../../domain/usecases/get_emergency_cases.dart';

/// The open SOS cases and the compound emergency, if any.
typedef EmergencyBoard = (List<SosCaseEntity>, CompoundEmergencyEntity?);

ResultFuture<EmergencyBoard> loadEmergencyBoard() =>
    StaffCompound.run((compoundId) async {
      final casesFuture = serviceLocator<GetEmergencyCases>()(
        GetEmergencyCasesParams(compoundId: compoundId, openOnly: true),
      );
      final emergencyFuture =
          serviceLocator<GetCompoundEmergency>()(compoundId);
      final cases = await casesFuture;
      final emergency = await emergencyFuture;
      final failure =
          cases.getLeft().toNullable() ?? emergency.getLeft().toNullable();
      if (failure != null) return Left(failure);
      return Right((
        cases.getOrElse((_) => const []),
        emergency.getOrElse((_) => null),
      ));
    });
