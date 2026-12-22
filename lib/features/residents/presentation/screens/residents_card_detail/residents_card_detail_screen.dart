import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../domain/entities/residents_backend_entities.dart';
import '../../residents_routes.dart';
import 'widgets/residents_card_detail_view_body.dart';

class ResidentsCardDetailScreen extends StatelessWidget {
  const ResidentsCardDetailScreen({super.key, required this.card});

  final ResidentCardRowEntity card;

  Future<void> _openBlock(BuildContext context) async {
    final isBlocked = await context.push<bool>(
      ResidentsRoutes.blockCard(card.credentialId),
      extra: card,
    );
    if (isBlocked == true && context.mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow:
          AppBackRow(title: LocaleKeys.residentsBackendCardDetailTitle.tr()),
      body: ResidentsCardDetailViewBody(card: card),
      pinned: card.status == null || card.status == 'active'
          ? AppPinnedActions(
              explanation: LocaleKeys.residentsBlockCardHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsBlockCardBlock.tr(),
                icon: AppIcons.ban,
                onPressed: () => _openBlock(context),
              ),
            )
          : null,
    );
  }
}
