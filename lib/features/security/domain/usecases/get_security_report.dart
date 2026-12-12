import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_incident_records.dart';
import '../repositories/security_repository.dart';

class GetSecurityReportParams extends Equatable {
  const GetSecurityReportParams({required this.compoundId, required this.range});

  final int compoundId;
  final SecurityReportRange range;

  @override
  List<Object?> get props => [compoundId, range];
}

class GetSecurityReport
    extends UseCase<SecurityReportEntity, GetSecurityReportParams> {
  const GetSecurityReport(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityReportEntity> call(GetSecurityReportParams params) =>
      _repository.getReport(compoundId: params.compoundId, range: params.range);
}
