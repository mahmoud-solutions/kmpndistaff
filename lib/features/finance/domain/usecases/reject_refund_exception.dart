import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

class RejectRefundExceptionParams extends Equatable {
  const RejectRefundExceptionParams({
    required this.refundId,
    required this.reason,
  });

  final String refundId;
  final String reason;

  @override
  List<Object?> get props => [refundId, reason];
}

/// reject_refund_exception.
class RejectRefundException extends UseCase<void, RejectRefundExceptionParams> {
  const RejectRefundException(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(RejectRefundExceptionParams params) => _repository
      .rejectRefundException(refundId: params.refundId, reason: params.reason);
}
