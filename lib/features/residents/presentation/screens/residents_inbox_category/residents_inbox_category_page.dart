import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../../auth/presentation/staff_compound.dart';
import '../../../domain/usecases/decide_household_member.dart';
import '../../../domain/usecases/get_residents_inbox.dart';
import '../../manger/cubits/residents_inbox_category_cubit/residents_inbox_category_cubit.dart';
import 'residents_inbox_category_screen.dart';

class ResidentsInboxCategoryPage extends StatelessWidget {
  const ResidentsInboxCategoryPage({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResidentsInboxCategoryCubit(
        serviceLocator<GetResidentsInbox>(),
        serviceLocator<DecideHouseholdMember>(),
        compoundId: StaffCompound.id ?? 0,
        kind: kind,
      )..getRows(),
      child: ResidentsInboxCategoryScreen(kind: kind),
    );
  }
}
