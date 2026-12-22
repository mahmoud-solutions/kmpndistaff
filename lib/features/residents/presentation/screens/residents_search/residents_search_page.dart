import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../../auth/presentation/staff_compound.dart';
import '../../../domain/usecases/search_compound_residents.dart';
import '../../manger/cubits/residents_search_cubit/residents_search_cubit.dart';
import 'residents_search_screen.dart';

class ResidentsSearchPage extends StatelessWidget {
  const ResidentsSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResidentsSearchCubit(
        serviceLocator<SearchCompoundResidents>(),
        compoundId: StaffCompound.id ?? 0,
      )..getResidents(),
      child: const ResidentsSearchScreen(),
    );
  }
}
