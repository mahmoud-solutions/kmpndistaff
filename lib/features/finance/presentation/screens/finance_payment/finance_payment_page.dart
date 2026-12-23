import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/get_finance_payment_detail_use_case.dart';
import '../../manger/cubits/finance_payment_cubit/finance_payment_cubit.dart';
import 'finance_payment_screen.dart';

class FinancePaymentPage extends StatelessWidget {
  const FinancePaymentPage({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinancePaymentCubit(
        serviceLocator<GetFinancePaymentDetailUseCase>(),
        paymentId: paymentId,
      )..getPayment(),
      child: const FinancePaymentScreen(),
    );
  }
}
