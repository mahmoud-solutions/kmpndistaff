import 'package:flutter/widgets.dart';

class AppFlagScope extends StatefulWidget {
  const AppFlagScope(
      {super.key, required this.builder, this.initialValue = false});

  final Widget Function(
      BuildContext context, bool value, ValueChanged<bool> onChanged) builder;
  final bool initialValue;

  @override
  State<AppFlagScope> createState() => _AppFlagScopeState();
}

class _AppFlagScopeState extends State<AppFlagScope> {
  late bool _value = widget.initialValue;

  void _set(bool value) => setState(() => _value = value);

  @override
  Widget build(BuildContext context) => widget.builder(context, _value, _set);
}
