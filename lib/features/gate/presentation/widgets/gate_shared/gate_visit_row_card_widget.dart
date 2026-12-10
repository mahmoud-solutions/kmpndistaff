import 'package:flutter/widgets.dart';

import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../domain/entities/gate_visit_entity.dart';

class GateVisitRowCardWidget extends StatelessWidget {
  const GateVisitRowCardWidget(
      {super.key, required this.visit, this.onTap, this.onLongPress});

  final GateVisitEntity visit;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: AppListRowCard(
        letter: visit.letter,
        icon: visit.icon,
        title: visit.title,
        subtitle: visit.subtitle,
        onTap: onTap ?? () {},
        trailing: AppRowTimeTrailing(time: visit.time, isLate: visit.isLate),
      ),
    );
  }
}
