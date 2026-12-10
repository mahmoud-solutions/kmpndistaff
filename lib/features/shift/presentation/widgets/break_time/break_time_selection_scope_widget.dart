import 'package:flutter/widgets.dart';

class BreakTimeSelectionScopeWidget extends StatefulWidget {
  const BreakTimeSelectionScopeWidget(
      {super.key, required this.builder, this.initialIndex = 0});

  final Widget Function(
          BuildContext context, int selectedIndex, ValueChanged<int> onSelected)
      builder;
  final int initialIndex;

  @override
  State<BreakTimeSelectionScopeWidget> createState() =>
      _BreakTimeSelectionScopeWidgetState();
}

class _BreakTimeSelectionScopeWidgetState
    extends State<BreakTimeSelectionScopeWidget> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _selectedIndex, _select);
}
