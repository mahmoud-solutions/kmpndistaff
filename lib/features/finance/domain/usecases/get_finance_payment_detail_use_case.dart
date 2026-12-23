import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_payment_detail_entity.dart';
import '../repositories/finance_repository.dart';

class GetFinancePaymentDetailUseCase extends UseCase<FinancePaymentDetailEntity, String> {
  const GetFinancePaymentDetailUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<FinancePaymentDetailEntity> call(String params) => financeRepository.getPaymentDetail(params);
}
