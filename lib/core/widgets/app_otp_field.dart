import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import 'app_otp_box.dart';

class AppOtpField extends StatefulWidget {
  const AppOtpField(
      {super.key, this.length = 4, this.onCompleted, this.autofocus = true});

  final int length;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _lastCompletedCode = ''; //

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _focusNode.addListener(_onChanged);
  }

  void _onChanged() {
    setState(() {});
    final text = _controller.text; //
    if (text.length < widget.length) _lastCompletedCode = ''; //
    if (text.length == widget.length && text != _lastCompletedCode) { //
      _lastCompletedCode = text; //
      widget.onCompleted?.call(text); //
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    return Stack( //
        alignment: Alignment.center,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final gap = widget.length > 4 ? AppSpace.s8 : AppSpace.s12;
                final totalGap = gap * (widget.length - 1);
                final maxBoxWidth = constraints.maxWidth.isFinite
                    ? ((constraints.maxWidth - totalGap) / widget.length)
                        .floorToDouble()
                    : AppSizes.otpBox;
                final boxWidth =
                    math.min(AppSizes.otpBox, math.max(0.0, maxBoxWidth));
                final boxHeight = boxWidth < AppSizes.otpBox
                    ? AppSizes.field
                    : AppSizes.otpBox;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) SizedBox(width: gap),
                      AppOtpBox(
                        digit: i < code.length ? code[i] : '',
                        isFocused: _focusNode.hasFocus &&
                            i ==
                                (code.length < widget.length
                                    ? code.length
                                    : widget.length - 1),
                        width: boxWidth,
                        height: boxHeight,
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          Positioned.fill( //
            child: Opacity( //
              opacity: 0, //
              child: TextField( //
                controller: _controller, //
                focusNode: _focusNode, //
                autofocus: widget.autofocus, //
                keyboardType: TextInputType.number, //
                autofillHints: const [AutofillHints.oneTimeCode], //
                inputFormatters: [ //
                  FilteringTextInputFormatter.digitsOnly, //
                  LengthLimitingTextInputFormatter(widget.length), //
                ], //
                expands: true, //
                maxLines: null, //
                enableInteractiveSelection: false, //
                showCursor: false, //
                cursorColor: AppColors.transparent, //
                decoration: const InputDecoration.collapsed(hintText: null), //
              ), //
            ), //
          ), //
        ],
    ); //
  }
}
