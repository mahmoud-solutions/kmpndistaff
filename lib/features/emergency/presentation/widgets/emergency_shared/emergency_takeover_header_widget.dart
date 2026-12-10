import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_takeover_hero.dart';

class EmergencyTakeoverHeaderWidget extends StatelessWidget {
  const EmergencyTakeoverHeaderWidget({
    super.key,
    required this.timeLabel,
    required this.icon,
    required this.title,
    required this.line,
  });

  final String timeLabel;
  final IconData icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppStatusChip(icon: AppIcons.clock, label: timeLabel),
        Gap.h24,
        AppTakeoverHero(icon: icon, title: title, line: line),
      ],
    );
  }
}
