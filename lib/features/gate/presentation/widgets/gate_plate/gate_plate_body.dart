import 'package:flutter/widgets.dart';

import '../../../domain/entities/gate_plate_entity.dart';
import 'gate_plate_form_widget.dart';

class GatePlateBody extends StatelessWidget {
  const GatePlateBody(
      {super.key,
      required this.recentPlates,
      this.onCameraPressed,
      this.lettersController,
      this.digitsController});

  final List<GatePlateEntity> recentPlates;
  final VoidCallback? onCameraPressed;
  final TextEditingController? lettersController;
  final TextEditingController? digitsController;

  @override
  Widget build(BuildContext context) {
    return GatePlateFormWidget(
      recentPlates: recentPlates,
      onCameraPressed: onCameraPressed,
      lettersController: lettersController,
      digitsController: digitsController,
    );
  }
}
