import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_pressable.dart';

class AppReplyBar extends StatefulWidget {
  const AppReplyBar(
      {super.key, required this.hint, required this.sendLabel, this.onSend});

  final String hint;
  final String sendLabel;
  final ValueChanged<String>? onSend;

  @override
  State<AppReplyBar> createState() => _AppReplyBarState();
}

class _AppReplyBarState extends State<AppReplyBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend?.call(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.field,
      padding: EdgeInsetsDirectional.only(
          start: AppSpace.s20, end: AppSizes.replyBarInset),
      decoration:
          BoxDecoration( //
              color: palette.card, //
              border: palette.cardBorder, //
              borderRadius: AppRadii.pillAll), //
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: AppTextStyles.body.tint(palette.text),
              cursorColor: palette.text,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: AppTextStyles.body.tint(palette.textSecondary),
              ),
            ),
          ),
          AppPressable(
            onTap: _send,
            semanticLabel: widget.sendLabel,
            builder: (context, pressed) => Container(
              width: AppSizes.roundButton,
              height: AppSizes.roundButton,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: palette.isDark ? AppColors.lime : AppColors.ink,
                  shape: BoxShape.circle),
              child: Icon(
                AppIcons.send,
                size: AppSizes.iconInCircle,
                color: palette.isDark ? AppColors.ink : AppColors.lime,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
