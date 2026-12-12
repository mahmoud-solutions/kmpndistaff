import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/gate_resident_entity.dart';
import 'gate_walk_in_details_card_widget.dart';
import 'gate_walk_in_previous_visitors_widget.dart';

class GateWalkInFormWidget extends StatefulWidget {
  const GateWalkInFormWidget(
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

  /// Given by the screen when it sends the request; else kept here.
  final TextEditingController? visitorNameController;
  final TextEditingController? noteController;
  final VoidCallback? onChangeResidentPressed;
  final VoidCallback? onCallResidentPressed;

  /// Earlier visitors belong to a resident, so they show once one is picked.
  final bool isResidentChosen;

  @override
  State<GateWalkInFormWidget> createState() => _GateWalkInFormWidgetState();
}

class _GateWalkInFormWidgetState extends State<GateWalkInFormWidget> {
  late final TextEditingController _ownController = TextEditingController();

  TextEditingController get _visitorNameController =>
      widget.visitorNameController ?? _ownController;

  void _fillVisitorName(String name) {
    _visitorNameController
      ..text = name
      ..selection = TextSelection.collapsed(offset: name.length);
  }

  @override
  void dispose() {
    _ownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateWalkInDetailsCardWidget(
              resident: widget.resident,
              visitorNameController: _visitorNameController,
              noteController: widget.noteController,
              onChangeResidentPressed: widget.onChangeResidentPressed,
              onCallResidentPressed: widget.onCallResidentPressed,
              isResidentChosen: widget.isResidentChosen),
          if (widget.isResidentChosen && widget.previousVisitors.isNotEmpty) ...[
            AppSectionHeader(
                title: LocaleKeys.gateWalkInPreviousVisitors
                    .tr(namedArgs: {'name': widget.resident.name})),
            GateWalkInPreviousVisitorsWidget(
                names: widget.previousVisitors,
                onNameSelected: _fillVisitorName),
          ],
        ],
      ),
    );
  }
}
