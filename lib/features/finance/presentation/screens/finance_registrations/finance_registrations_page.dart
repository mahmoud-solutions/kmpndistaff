import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/get_finance_registrations_use_case.dart';
import '../../manger/cubits/finance_registrations_cubit/finance_registrations_cubit.dart';
import 'finance_registrations_screen.dart';

class FinanceRegistrationsPage extends StatelessWidget {
  const FinanceRegistrationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceRegistrationsCubit(
          serviceLocator<GetFinanceRegistrationsUseCase>())
        ..getRegistrations(),
      child: const FinanceRegistrationsScreen(),
    );
  }
}
