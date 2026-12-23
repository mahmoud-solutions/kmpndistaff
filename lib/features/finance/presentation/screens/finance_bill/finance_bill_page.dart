import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/get_finance_bill_detail_use_case.dart';
import '../../../domain/usecases/post_finance_bill_reminder_use_case.dart';
import '../../manger/cubits/finance_bill_cubit/finance_bill_cubit.dart';
import 'finance_bill_screen.dart';

class FinanceBillPage extends StatelessWidget {
  const FinanceBillPage({super.key, required this.billId});

  final String billId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceBillCubit(
        serviceLocator<GetFinanceBillDetailUseCase>(),
        serviceLocator<PostFinanceBillReminderUseCase>(),
        billId: billId,
      )..getBill(),
      child: const FinanceBillScreen(),
    );
  }
}
