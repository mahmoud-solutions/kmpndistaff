import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_chat_bubble.dart';
import '../../../domain/entities/residents_chat_message_entity.dart';
import 'residents_complaint_header_card_widget.dart';

class ResidentsComplaintBody extends StatelessWidget {
  const ResidentsComplaintBody({
    super.key,
    required this.statusIcon,
    required this.statusLabel,
    required this.title,
    required this.from,
    required this.messages,
  });

  final IconData statusIcon;
  final String statusLabel;
  final String title;
  final String from;
  final List<ResidentsChatMessageEntity> messages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResidentsComplaintHeaderCardWidget(
            statusIcon: statusIcon,
            statusLabel: statusLabel,
            title: title,
            from: from,
          ),
          Gap.h24,
          for (var i = 0; i < messages.length; i++) ...[
            if (i > 0) Gap.h12,
            AppChatBubble(
                text: messages[i].text,
                time: messages[i].time,
                isFromStaff: messages[i].isFromStaff),
          ],
        ],
      ),
    );
  }
}
