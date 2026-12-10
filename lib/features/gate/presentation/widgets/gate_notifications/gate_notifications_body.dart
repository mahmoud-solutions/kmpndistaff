import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';
import '../../../domain/entities/gate_notification_entity.dart';
import '../../../domain/entities/gate_notification_section_entity.dart';
import 'gate_notifications_section_widget.dart';

class GateNotificationsBody extends StatelessWidget {
  const GateNotificationsBody({
    super.key,
    required this.filters,
    required this.sections,
    this.onMarkAllReadPressed,
    this.onNotificationPressed,
  });

  final List<String> filters;
  final List<GateNotificationSectionEntity> sections;
  final VoidCallback? onMarkAllReadPressed;
  final ValueChanged<GateNotificationEntity>? onNotificationPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSegmentedControl(labels: filters),
          for (final section in sections)
            GateNotificationsSectionWidget(
              section: section,
              onLinkPressed: onMarkAllReadPressed,
              onNotificationPressed: onNotificationPressed,
            ),
        ],
      ),
    );
  }
}
