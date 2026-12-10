import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/sos_case_entity.dart';
import '../repositories/emergency_repository.dart';

class GetEmergencyCasesParams extends Equatable {
  const GetEmergencyCasesParams({
    required this.compoundId,
    required this.openOnly,
  });

  final int compoundId;
  final bool openOnly;

  @override
  List<Object?> get props => [compoundId, openOnly];
}

/// emergency_cases: open ones, or the finished log.
class GetEmergencyCases
    extends UseCase<List<SosCaseEntity>, GetEmergencyCasesParams> {
  const GetEmergencyCases(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultFuture<List<SosCaseEntity>> call(GetEmergencyCasesParams params) =>
      _repository.getCases(
          compoundId: params.compoundId, openOnly: params.openOnly);
}
