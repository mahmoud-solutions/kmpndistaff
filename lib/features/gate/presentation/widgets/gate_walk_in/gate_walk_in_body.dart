import 'package:flutter/widgets.dart';

import '../../../domain/entities/gate_resident_entity.dart';
import 'gate_walk_in_form_widget.dart';

class GateWalkInBody extends StatelessWidget {
  const GateWalkInBody(
      {super.key,
      required this.resident,
      required this.previousVisitors,
      this.visitorNameController,
      this.noteController,
      this.onChangeResidentPressed,
      this.onCallResidentPressed,
      this.isResidentChosen = true});

  final GateResidentEntity resident;
  final List<String> previousVisitors;
  final TextEditingController? visitorNameController;
  final TextEditingController? noteController;
  final VoidCallback? onChangeResidentPressed;
  final VoidCallback? onCallResidentPressed;
  final bool isResidentChosen;

  @override
  Widget build(BuildContext context) {
    return GateWalkInFormWidget(
      resident: resident,
      previousVisitors: previousVisitors,
      visitorNameController: visitorNameController,
      noteController: noteController,
      onChangeResidentPressed: onChangeResidentPressed,
      onCallResidentPressed: onCallResidentPressed,
      isResidentChosen: isResidentChosen,
    );
  }
}
