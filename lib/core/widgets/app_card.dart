import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(AppSpace.s20),
      decoration: BoxDecoration(
          border: context.palette.cardBorder, //
          color: context.palette.card, borderRadius: AppRadii.cardAll),
      child: child,
    );
  }
}
