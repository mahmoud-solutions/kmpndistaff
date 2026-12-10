import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';

class AppSpacedColumn extends StatelessWidget {
  const AppSpacedColumn({super.key, required this.children, this.gap});

  final List<Widget> children;
  final Widget? gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) gap ?? Gap.h8,
          children[i]
        ],
      ],
    );
  }
}
