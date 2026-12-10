import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/gate_visit_request_entity.dart';
import 'gate_waiting_countdown_hero_widget.dart';
import 'gate_waiting_details_card_widget.dart';

class GateWaitingBody extends StatelessWidget {
  const GateWaitingBody({
    super.key,
    required this.request,
    required this.deliveredLine,
    required this.totalSeconds,
    required this.initialSeconds,
    this.onTimeUp,
    this.onApprovedPreview,
    this.onRefusedPreview,
  });

  final GateVisitRequestEntity request;
  final String deliveredLine;
  final int totalSeconds;
  final int initialSeconds;
  final VoidCallback? onTimeUp;
  final VoidCallback? onApprovedPreview;
  final VoidCallback? onRefusedPreview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onApprovedPreview,
            onLongPress: onRefusedPreview,
            child: GateWaitingCountdownHeroWidget(
              residentName: request.residentName,
              deliveredLine: deliveredLine,
              totalSeconds: totalSeconds,
              initialSeconds: initialSeconds,
              onTimeUp: onTimeUp,
            ),
          ),
          Gap.h12,
          GateWaitingDetailsCardWidget(request: request),
        ],
      ),
    );
  }
}
