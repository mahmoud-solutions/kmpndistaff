import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/security_incident_entity.dart';
import '../../../domain/entities/security_late_guard_entity.dart';
import 'security_home_incidents_section_widget.dart';
import 'security_home_late_guard_card_widget.dart';
import 'security_home_shortcuts_widget.dart';
import 'security_home_top_sheet_widget.dart';

class SecurityHomeBody extends StatelessWidget {
  const SecurityHomeBody({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openIncidentsCount,
    required this.patrolDoneCount,
    required this.patrolTotalCount,
    required this.incidents,
    this.lateGuard,
    this.onLateGuardCallPressed,
    this.onOpenIncidentsPressed,
    this.onPatrolPressed,
    this.onViewAllPressed,
    this.onIncidentPressed,
    this.onShortcutPressed,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openIncidentsCount;
  final int patrolDoneCount;
  final int patrolTotalCount;
  final List<SecurityIncidentEntity> incidents;

  /// Hidden when nobody is late.
  final SecurityLateGuardEntity? lateGuard;
  final VoidCallback? onLateGuardCallPressed;
  final VoidCallback? onOpenIncidentsPressed;
  final VoidCallback? onPatrolPressed;
  final VoidCallback? onViewAllPressed;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;
  final ValueChanged<int>? onShortcutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecurityHomeTopSheetWidget(
          staffName: staffName,
          roleName: roleName,
          postName: postName,
          openIncidentsCount: openIncidentsCount,
          patrolDoneCount: patrolDoneCount,
          patrolTotalCount: patrolTotalCount,
          onOpenIncidentsPressed: onOpenIncidentsPressed,
          onPatrolPressed: onPatrolPressed,
        ),
        Gap.h16,
        SecurityHomeShortcutsWidget(onShortcutPressed: onShortcutPressed),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecurityHomeIncidentsSectionWidget(
                incidents: incidents,
                onViewAllPressed: onViewAllPressed,
                onIncidentPressed: onIncidentPressed,
              ),
              if (lateGuard case final guard?) ...[
                Gap.h12,
                SecurityHomeLateGuardCardWidget(
                    guard: guard, onCallPressed: onLateGuardCallPressed),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
