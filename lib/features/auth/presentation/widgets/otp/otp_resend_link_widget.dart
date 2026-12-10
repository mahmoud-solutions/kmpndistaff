import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_text_link.dart';

class OtpResendLinkWidget extends StatefulWidget {
  const OtpResendLinkWidget(
      {super.key, required this.seconds, this.onResendPressed});

  final int seconds;
  final VoidCallback? onResendPressed;

  @override
  State<OtpResendLinkWidget> createState() => _OtpResendLinkWidgetState();
}

class _OtpResendLinkWidgetState extends State<OtpResendLinkWidget> {
  late int _secondsLeft = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_secondsLeft <= 0) {
      _timer?.cancel();
      return;
    }
    setState(() => _secondsLeft--);
  }

  void _resend() {
    setState(() => _secondsLeft = widget.seconds);
    _startTimer();
    widget.onResendPressed?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _secondsLeft <= 0;
    return AppTextLink(
      label: canResend
          ? LocaleKeys.authResend.tr()
          : LocaleKeys.authResendIn
              .tr(namedArgs: {'time': formatCountdown(_secondsLeft)}),
      onPressed: canResend ? _resend : null,
    );
  }
}
