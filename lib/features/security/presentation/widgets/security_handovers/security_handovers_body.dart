import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/security_handover_entity.dart';
import 'security_handovers_list_widget.dart';
import 'security_handovers_summary_card_widget.dart';

class SecurityHandoversBody extends StatelessWidget {
  const SecurityHandoversBody(
      {super.key, required this.todayCount, required this.handovers});

  final int todayCount;
  final List<SecurityHandoverEntity> handovers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecurityHandoversSummaryCardWidget(count: todayCount),
          Gap.h12,
          SecurityHandoversListWidget(handovers: handovers),
        ],
      ),
    );
  }
}
