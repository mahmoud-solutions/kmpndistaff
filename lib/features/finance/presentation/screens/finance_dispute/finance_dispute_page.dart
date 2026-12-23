import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/decide_finance_dispute.dart';
import '../../../domain/usecases/get_finance_dispute_detail.dart';
import '../../../domain/usecases/open_finance_dispute.dart';
import '../../manger/cubits/finance_dispute_cubit/finance_dispute_cubit.dart';
import 'finance_dispute_screen.dart';

class FinanceDisputePage extends StatelessWidget {
  const FinanceDisputePage({super.key, required this.disputeId});

  final String disputeId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceDisputeCubit(
        serviceLocator<GetFinanceDisputeDetail>(),
        serviceLocator<OpenFinanceDispute>(),
        serviceLocator<DecideFinanceDispute>(),
        disputeId: disputeId,
      )..getDetail(),
      child: const FinanceDisputeScreen(),
    );
  }
}
