import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../domain/entities/desk_backend_entities.dart';
import '../../desk_routes.dart';
import '../../helpers/desk_found_item_texts.dart';
import 'widgets/desk_lost_item_detail_view_body.dart';

class DeskLostItemDetailScreen extends StatelessWidget {
  const DeskLostItemDetailScreen({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  Future<void> _openHandover(BuildContext context) async {
    final isHandedOver =
        await context.push<bool>(DeskRoutes.lostItemHandover(item.id), extra: item);
    if (isHandedOver == true && context.mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: DeskFoundItemTexts.kind(item.what)),
      body: DeskLostItemDetailViewBody(item: item),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskLostItemHandoverHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskLostItemHandToResident.tr(),
          icon: AppIcons.handshake,
          onPressed: () => _openHandover(context),
        ),
      ),
    );
  }
}
