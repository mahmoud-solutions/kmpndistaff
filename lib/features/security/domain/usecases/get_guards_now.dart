import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

class GetGuardsNowParams extends Equatable {
  const GetGuardsNowParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final SecurityGuardsFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// guards_now: the guards on shift now.
class GetGuardsNow
    extends UseCase<List<SecurityGuardNowEntity>, GetGuardsNowParams> {
  const GetGuardsNow(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityGuardNowEntity>> call(GetGuardsNowParams params) =>
      _repository.getGuardsNow(
          compoundId: params.compoundId, filter: params.filter);
}
