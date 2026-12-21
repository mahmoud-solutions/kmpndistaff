import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../domain/entities/desk_backend_entities.dart';
import '../../helpers/desk_found_item_texts.dart';
import '../../manger/cubits/desk_lost_item_handover_cubit/desk_lost_item_handover_cubit.dart';
import '../../manger/cubits/desk_lost_item_handover_cubit/desk_lost_item_handover_state.dart';
import 'widgets/desk_lost_item_handover_view_body.dart';

class DeskLostItemHandoverScreen extends StatelessWidget {
  const DeskLostItemHandoverScreen({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeskLostItemHandoverCubit, DeskLostItemHandoverState>(
      listener: (context, state) {
        if (state is DeskLostItemHandoverHandOverFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is DeskLostItemHandoverHandOverSuccessState) {
          context.showAppMessage(LocaleKeys.deskLostItemHandedOver.tr(
              namedArgs: {'name': state.report.reporterName ?? ''}));
          context.pop(true);
        }
      },
      child: AppScaffold(
        backRow: AppBackRow(
          title: LocaleKeys.deskLostItemHandoverTitle
              .tr(namedArgs: {'item': DeskFoundItemTexts.kind(item.what)}),
        ),
        body: DeskLostItemHandoverViewBody(item: item),
      ),
    );
  }
}
