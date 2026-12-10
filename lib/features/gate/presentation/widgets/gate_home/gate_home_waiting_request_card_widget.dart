import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../domain/entities/gate_waiting_request_entity.dart';
import 'gate_home_waiting_request_actions_widget.dart';
import 'gate_home_waiting_request_header_widget.dart';

class GateHomeWaitingRequestCardWidget extends StatelessWidget {
  const GateHomeWaitingRequestCardWidget(
      {super.key,
      required this.request,
      this.onCallPressed,
      this.onCancelPressed});

  final GateWaitingRequestEntity request;
  final VoidCallback? onCallPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateHomeWaitingRequestHeaderWidget(request: request),
          Gap.h16,
          GateHomeWaitingRequestActionsWidget(
              onCallPressed: onCallPressed, onCancelPressed: onCancelPressed),
        ],
      ),
    );
  }
}
