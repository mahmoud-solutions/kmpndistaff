import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_countdown_chip.dart';
import '../../../../../core/widgets/app_letter_avatar.dart';
import '../../../domain/entities/gate_waiting_request_entity.dart';

class GateHomeWaitingRequestHeaderWidget extends StatelessWidget {
  const GateHomeWaitingRequestHeaderWidget({super.key, required this.request});

  final GateWaitingRequestEntity request;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        AppLetterAvatar(letter: request.letter),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(request.visitorName,
                  style: AppTextStyles.rowTitle.tint(palette.text)),
              Text(request.destination,
                  style: AppTextStyles.secondary.tint(palette.textSecondary)),
            ],
          ),
        ),
        Gap.w12,
        AppCountdownChip(initialSeconds: request.secondsLeft),
      ],
    );
  }
}
