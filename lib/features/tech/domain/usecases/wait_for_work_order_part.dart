import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class WaitForWorkOrderPartParams extends Equatable {
  const WaitForWorkOrderPartParams({
    required this.id,
    required this.partName,
    required this.broughtBy,
    required this.version,
  });

  final String id;
  final String partName;
  final String broughtBy;
  final int version;

  @override
  List<Object?> get props => [id, partName, broughtBy, version];
}

/// wo_wait_for_part (brought by resident or technician).
class WaitForWorkOrderPart extends UseCase<void, WaitForWorkOrderPartParams> {
  const WaitForWorkOrderPart(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(WaitForWorkOrderPartParams params) => _repository.waitForPart(
      id: params.id,
      partName: params.partName,
      broughtBy: params.broughtBy,
      version: params.version);
}
