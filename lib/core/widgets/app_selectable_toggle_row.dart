import 'package:flutter/widgets.dart';

import 'app_toggle_row.dart';

class AppSelectableToggleRow extends StatefulWidget {
  const AppSelectableToggleRow(
      {super.key,
      required this.title,
      this.line,
      this.initialValue = false,
      this.onChanged});

  final String title;
  final String? line;
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  @override
  State<AppSelectableToggleRow> createState() => _AppSelectableToggleRowState();
}

class _AppSelectableToggleRowState extends State<AppSelectableToggleRow> {
  late bool _isOn = widget.initialValue;

  void _toggle(bool value) {
    setState(() => _isOn = value);
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return AppToggleRow(
        title: widget.title,
        line: widget.line,
        isOn: _isOn,
        onChanged: _toggle);
  }
}
