import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; //

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../manger/cubits/desk_found_item_cubit/desk_found_item_cubit.dart'; //
import '../../manger/cubits/desk_found_item_cubit/desk_found_item_state.dart'; //
import 'desk_found_item_kind_chips_widget.dart'; //
import 'desk_found_item_photo_widget.dart'; //

class DeskFoundItemBody extends StatelessWidget {
  const DeskFoundItemBody({
    super.key,
    required this.onAddPhotoPressed, //
    this.onPlacePressed,
  });

  final VoidCallback onAddPhotoPressed; //
  final VoidCallback? onPlacePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final form = context.read<DeskFoundItemCubit>(); //
    return BlocBuilder<DeskFoundItemCubit, DeskFoundItemState>( //
      builder: (context, state) => Padding( //
        padding: AppSpace.screenHorizontal, //
        child: Column( //
          crossAxisAlignment: CrossAxisAlignment.stretch, //
          children: [ //
            AppCard( //
              child: Column( //
                crossAxisAlignment: CrossAxisAlignment.start, //
                children: [ //
                  Text(LocaleKeys.deskFoundItemWhatIsIt.tr(), //
                      style: AppTextStyles.label.tint(palette.textSecondary)), //
                  Gap.h8, //
                  DeskFoundItemKindChipsWidget( //
                    selectedKindCode: state.kindCode, //
                    onKindSelected: form.selectKind, //
                  ), //
                  Gap.h16, //
                  AppTextField( //
                    label: LocaleKeys.deskFoundItemDescription.tr(), //
                    icon: AppIcons.pencil, //
                    controller: form.descriptionController, //
                  ), //
                  Gap.h16, //
                  AppTextField( //
                    label: LocaleKeys.deskFoundItemWhereFound.tr(), //
                    icon: AppIcons.mapPin, //
                    controller: form.placeController, //
                    isReadOnly: onPlacePressed != null, //
                    onTap: onPlacePressed, //
                  ), //
                  Gap.h16, //
                  AppTextField( //
                    label: LocaleKeys.deskFoundItemWhereKept.tr(), //
                    icon: AppIcons.archive, //
                    controller: form.storagePlaceController, //
                  ), //
                ], //
              ), //
            ), //
            Gap.h12, //
            DeskFoundItemPhotoWidget( //
              photoBytes: state.photoBytes, //
              onAddPhotoPressed: onAddPhotoPressed, //
              onDeletePhotoPressed: form.deletePhoto, //
            ), //
          ], //
        ), //
      ), //
    );
  }
}
