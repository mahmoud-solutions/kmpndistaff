import 'dart:async';

import 'package:flutter/widgets.dart';

import '../helpers/helper_functions.dart';
import '../theme/app_icons.dart';
import 'app_status_chip.dart';

class AppCountdownChip extends StatefulWidget {
  const AppCountdownChip(
      {super.key, required this.initialSeconds, this.labelBuilder});

  final int initialSeconds;
  final String Function(String time)? labelBuilder;

  @override
  State<AppCountdownChip> createState() => _AppCountdownChipState();
}

class _AppCountdownChipState extends State<AppCountdownChip> {
  late int _secondsLeft = widget.initialSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_secondsLeft <= 0) {
      _timer?.cancel();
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
    final time = formatCountdown(_secondsLeft);
    return AppStatusChip(
        icon: AppIcons.timer, label: widget.labelBuilder?.call(time) ?? time);
  }
}
