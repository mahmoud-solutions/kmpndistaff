import 'package:flutter/widgets.dart';

class AppIndexScope extends StatefulWidget {
  const AppIndexScope(
      {super.key, required this.builder, this.initialIndex = 0});

  final Widget Function(
          BuildContext context, int selectedIndex, ValueChanged<int> onSelected)
      builder;
  final int initialIndex;

  @override
  State<AppIndexScope> createState() => _AppIndexScopeState();
}

class _AppIndexScopeState extends State<AppIndexScope> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _selectedIndex, _select);
}
