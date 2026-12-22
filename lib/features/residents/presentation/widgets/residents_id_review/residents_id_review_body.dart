import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; //

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/presentation/selection_cubit.dart'; //
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_photo_placeholder.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';
import '../../../../../core/widgets/app_storage_photo.dart'; //

class ResidentsIdReviewBody extends StatelessWidget {
  const ResidentsIdReviewBody({
    super.key, //
    required this.sides, //
    required this.facts, //
    this.photoPaths = const [], //
    this.photoBucket = '', //
  }); //

  final List<String> sides;
  final List<AppInfoLineData> facts;
  final List<String> photoPaths; //
  final String photoBucket; //

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photoPaths.isEmpty) ...[ //
            if (sides.isNotEmpty) ...[ //
              AppSelectableSegmentedControl(labels: sides), //
              Gap.h12, //
            ], //
            AppPhotoPlaceholder( //
                icon: AppIcons.idCard, //
                semanticLabel: //
                    LocaleKeys.residentsRegistrationReviewCard.tr()), //
          ] else //
            BlocProvider( //
              create: (_) => SelectionCubit(), //
              child: BlocBuilder<SelectionCubit, int>( //
                builder: (context, sideIndex) => Column( //
                  crossAxisAlignment: CrossAxisAlignment.stretch, //
                  children: [ //
                    if (sides.length > 1) ...[ //
                      AppSelectableSegmentedControl( //
                        labels: sides, //
                        initialIndex: sideIndex, //
                        onSelected: context.read<SelectionCubit>().select, //
                      ), //
                      Gap.h12, //
                    ], //
                    AppStoragePhoto( //
                      bucket: photoBucket, //
                      path: photoPaths[sideIndex.clamp(0, photoPaths.length - 1)], //
                      viewerPaths: photoPaths, //
                      semanticLabel: //
                          LocaleKeys.residentsRegistrationReviewCard.tr(), //
                    ), //
                  ], //
                ), //
              ), //
            ), //
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
