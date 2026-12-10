import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

class GetAdminAuditLogParams extends Equatable {
  const GetAdminAuditLogParams({
    required this.compoundId,
    this.section,
    this.from,
    this.to,
    this.before,
    required this.limit,
  });

  final int compoundId;
  final String? section;
  final String? from;
  final String? to;
  final String? before;
  final int limit;

  @override
  List<Object?> get props => [compoundId, section, from, to, before, limit];
}

/// audit_log.
class GetAdminAuditLog
    extends UseCase<List<AdminAuditEntryEntity>, GetAdminAuditLogParams> {
  const GetAdminAuditLog(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<AdminAuditEntryEntity>> call(
          GetAdminAuditLogParams params) =>
      _repository.getAuditLog(
          compoundId: params.compoundId,
          section: params.section,
          from: params.from,
          to: params.to,
          before: params.before,
          limit: params.limit);
}
