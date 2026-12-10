import 'package:flutter/widgets.dart';

import 'app_checkbox_row.dart';

class AppSelectableCheckboxRow extends StatefulWidget {
  const AppSelectableCheckboxRow(
      {super.key,
      required this.label,
      this.initialValue = false,
      this.onChanged});

  final String label;
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  @override
  State<AppSelectableCheckboxRow> createState() =>
      _AppSelectableCheckboxRowState();
}

class _AppSelectableCheckboxRowState extends State<AppSelectableCheckboxRow> {
  late bool _isChecked = widget.initialValue;

  void _toggle() {
    setState(() => _isChecked = !_isChecked);
    widget.onChanged?.call(_isChecked);
  }

  @override
  Widget build(BuildContext context) {
    return AppCheckboxRow(
        label: widget.label, isChecked: _isChecked, onTap: _toggle);
  }
}
