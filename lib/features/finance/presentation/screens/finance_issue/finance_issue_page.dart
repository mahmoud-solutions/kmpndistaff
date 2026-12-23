import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/get_finance_unit_targets_use_case.dart';
import '../../../domain/usecases/issue_finance_invoice_run.dart';
import '../../../domain/usecases/preview_finance_invoice_run.dart';
import '../../manger/cubits/finance_issue_cubit/finance_issue_cubit.dart';
import 'finance_issue_screen.dart';

class FinanceIssuePage extends StatelessWidget {
  const FinanceIssuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceIssueCubit(
        serviceLocator<GetFinanceUnitTargetsUseCase>(),
        serviceLocator<PreviewFinanceInvoiceRun>(),
        serviceLocator<IssueFinanceInvoiceRun>(),
        today: DateUtils.dateOnly(DateTime.now()),
      )..getTargets(),
      child: const FinanceIssueScreen(),
    );
  }
}
