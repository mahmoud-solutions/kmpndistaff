import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/security_gate_entity.dart';
import 'security_gates_gate_card_widget.dart';

class SecurityGatesBody extends StatelessWidget {
  const SecurityGatesBody({super.key, required this.gates, this.onCallPressed});

  final List<SecurityGateEntity> gates;
  final ValueChanged<SecurityGateEntity>? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < gates.length; i++) ...[
            if (i > 0) Gap.h12,
            SecurityGatesGateCardWidget(
              gate: gates[i],
              onCallPressed:
                  onCallPressed == null ? null : () => onCallPressed!(gates[i]),
            ),
          ],
        ],
      ),
    );
  }
}
