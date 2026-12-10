import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/gate_waiting_request_entity.dart';
import 'gate_home_waiting_request_card_widget.dart';

class GateHomeWaitingRequestsSectionWidget extends StatelessWidget {
  const GateHomeWaitingRequestsSectionWidget(
      {super.key,
      required this.requests,
      this.onSeeAllPressed,
      this.onCallPressed,
      this.onCancelPressed});

  final List<GateWaitingRequestEntity> requests;
  final VoidCallback? onSeeAllPressed;
  final ValueChanged<GateWaitingRequestEntity>? onCallPressed;
  final ValueChanged<GateWaitingRequestEntity>? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: LocaleKeys.gateHomeWaitingTitle.tr(),
          linkLabel: LocaleKeys.commonAll.tr(),
          onLinkPressed: onSeeAllPressed ?? () {},
        ),
        AppSpacedColumn(children: [
          for (final request in requests)
            GateHomeWaitingRequestCardWidget(
              request: request,
              onCallPressed:
                  onCallPressed == null ? null : () => onCallPressed!(request),
              onCancelPressed: onCancelPressed == null
                  ? null
                  : () => onCancelPressed!(request),
            )
        ]),
      ],
    );
  }
}
