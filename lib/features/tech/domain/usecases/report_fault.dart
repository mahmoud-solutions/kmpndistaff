import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class ReportFaultParams extends Equatable {
  const ReportFaultParams({
    required this.compoundId,
    required this.trade,
    required this.place,
    required this.description,
    required this.urgent,
  });

  final int compoundId;
  final String trade;
  final String place;
  final String description;
  final bool urgent;

  @override
  List<Object?> get props => [compoundId, trade, place, description, urgent];
}

/// report_fault seen in a common area.
class ReportFault extends UseCase<void, ReportFaultParams> {
  const ReportFault(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(ReportFaultParams params) => _repository.reportFault(
      compoundId: params.compoundId,
      trade: params.trade,
      place: params.place,
      description: params.description,
      urgent: params.urgent);
}
