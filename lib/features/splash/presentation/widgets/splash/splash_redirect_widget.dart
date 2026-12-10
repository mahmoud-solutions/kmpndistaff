import 'dart:async';

import 'package:flutter/widgets.dart';

class SplashRedirectWidget extends StatefulWidget {
  const SplashRedirectWidget(
      {super.key, required this.delay, required this.child, this.onFinished});

  final Duration delay;
  final Widget child;
  final VoidCallback? onFinished;

  @override
  State<SplashRedirectWidget> createState() => _SplashRedirectWidgetState();
}

class _SplashRedirectWidgetState extends State<SplashRedirectWidget> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () => widget.onFinished?.call());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
