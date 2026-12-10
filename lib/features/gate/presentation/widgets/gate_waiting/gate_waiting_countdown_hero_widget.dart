import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_step_data.dart';
import '../../../../../core/widgets/app_waiting_hero.dart';

class GateWaitingCountdownHeroWidget extends StatefulWidget {
  const GateWaitingCountdownHeroWidget({
    super.key,
    required this.residentName,
    required this.deliveredLine,
    required this.totalSeconds,
    required this.initialSeconds,
    this.onTimeUp,
  });

  final String residentName;
  final String deliveredLine;
  final int totalSeconds;
  final int initialSeconds;
  final VoidCallback? onTimeUp;

  @override
  State<GateWaitingCountdownHeroWidget> createState() =>
      _GateWaitingCountdownHeroWidgetState();
}

class _GateWaitingCountdownHeroWidgetState
    extends State<GateWaitingCountdownHeroWidget> {
  late int _secondsLeft = widget.initialSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_secondsLeft <= 1) {
      _timer?.cancel();
      setState(() => _secondsLeft = 0);
      widget.onTimeUp?.call();
      return;
    }
    setState(() => _secondsLeft--);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppWaitingHero(
      remainingSeconds: _secondsLeft,
      totalSeconds: widget.totalSeconds,
      title: LocaleKeys.gateWaitingHeroTitle
          .tr(namedArgs: {'name': widget.residentName}),
      line: widget.deliveredLine,
      steps: [
        AppStepData(label: LocaleKeys.gateWaitingStepSent.tr(), isDone: true),
        AppStepData(
            label: LocaleKeys.gateWaitingStepDelivered.tr(), isDone: true),
        AppStepData(label: LocaleKeys.gateWaitingStepSeen.tr(), isDone: false),
      ],
    );
  }
}
