import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../gate_routes.dart';
import 'gate_more_menu_list_widget.dart';
import 'gate_more_sign_out_button_widget.dart';

class GateMoreBody extends StatelessWidget {
  const GateMoreBody({
    super.key,
    required this.nextPatrolTime,
    required this.coverName,
    required this.nextShiftName,
    required this.shiftEndTime,
  });

  final String nextPatrolTime;
  final String coverName;
  final String nextShiftName;
  final String shiftEndTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onLongPress: () => context.push(GateRoutes.help),
          child: AppPageHeader(title: LocaleKeys.commonMore.tr()),
        ),
        GateMoreMenuListWidget(
          nextPatrolTime: nextPatrolTime,
          coverName: coverName,
          nextShiftName: nextShiftName,
          shiftEndTime: shiftEndTime,
        ),
        Gap.h24,
        const GateMoreSignOutButtonWidget(),
      ],
    );
  }
}
