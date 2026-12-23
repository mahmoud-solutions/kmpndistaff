import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_bill_detail_entity.dart';
import '../repositories/finance_repository.dart';

class GetFinanceBillDetailUseCase extends UseCase<FinanceBillDetailEntity, String> {
  const GetFinanceBillDetailUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<FinanceBillDetailEntity> call(String params) => financeRepository.getBillDetail(params);
}
