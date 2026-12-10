import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class ApproveTenantRequestParams extends Equatable {
  const ApproveTenantRequestParams({
    required this.requestId,
    required this.version,
  });

  final String requestId;
  final int version;

  @override
  List<Object?> get props => [requestId, version];
}

/// approve_tenant_request.
class ApproveTenantRequest extends UseCase<void, ApproveTenantRequestParams> {
  const ApproveTenantRequest(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(ApproveTenantRequestParams params) =>
      _repository.approveTenantRequest(
          requestId: params.requestId, version: params.version);
}
