import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import 'design_components_buttons_section_widget.dart';
import 'design_components_cards_section_widget.dart';
import 'design_components_colors_section_widget.dart';
import 'design_components_inputs_section_widget.dart';
import 'design_components_typography_section_widget.dart';

class DesignComponentsBody extends StatelessWidget {
  const DesignComponentsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DesignComponentsColorsSectionWidget(),
          DesignComponentsTypographySectionWidget(),
          DesignComponentsButtonsSectionWidget(),
          DesignComponentsInputsSectionWidget(),
          DesignComponentsCardsSectionWidget(),
        ],
      ),
    );
  }
}
