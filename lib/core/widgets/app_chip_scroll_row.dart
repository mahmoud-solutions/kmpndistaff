import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';

class AppChipScrollRow extends StatelessWidget {
  const AppChipScrollRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Gap.w8,
            children[i],
          ],
        ],
      ),
    );
  }
}
