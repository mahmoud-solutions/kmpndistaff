import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/entities/desk_backend_entities.dart';
import '../../../domain/usecases/get_lost_reports_for_item_use_case.dart';
import '../../../domain/usecases/put_found_item_handed_over_use_case.dart';
import '../../manger/cubits/desk_lost_item_handover_cubit/desk_lost_item_handover_cubit.dart';
import 'desk_lost_item_handover_screen.dart';

class DeskLostItemHandoverPage extends StatelessWidget {
  const DeskLostItemHandoverPage({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeskLostItemHandoverCubit(
        serviceLocator<GetLostReportsForItemUseCase>(),
        serviceLocator<PutFoundItemHandedOverUseCase>(),
        foundItemId: item.id,
      )..getLostReports(),
      child: DeskLostItemHandoverScreen(item: item),
    );
  }
}
