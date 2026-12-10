import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_info_line.dart';
import 'app_info_line_data.dart';

class AppInfoList extends StatelessWidget {
  const AppInfoList({super.key, required this.lines});

  final List<AppInfoLineData> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) Gap.h4,
          AppInfoLine(data: lines[i])
        ],
      ],
    );
  }
}
