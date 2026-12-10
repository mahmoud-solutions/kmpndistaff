import 'package:flutter/widgets.dart';

class AppLtrText extends StatelessWidget {
  const AppLtrText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(text, style: style, maxLines: 1),
    );
  }
}
