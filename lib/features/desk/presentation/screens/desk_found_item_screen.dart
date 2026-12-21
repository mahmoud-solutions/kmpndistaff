import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; //
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart'; //
import '../../../../core/helpers/pick_photo.dart'; //
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/usecases/post_found_item_use_case.dart'; //
import '../manger/cubits/desk_found_item_cubit/desk_found_item_cubit.dart'; //
import '../widgets/desk_found_item/desk_found_item_body.dart';

class DeskFoundItemScreen extends StatelessWidget {
  const DeskFoundItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider( //
      create: (_) => //
          DeskFoundItemCubit(serviceLocator<PostFoundItemUseCase>()), //
      child: Builder( //
        builder: (context) => AppScaffold( //
          backRow: AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()), //
          body: DeskFoundItemBody( //
            onAddPhotoPressed: () async { //
              final photoBytes = await attachPhoto(context); //
              if (photoBytes != null && context.mounted) { //
                context.read<DeskFoundItemCubit>().putPhoto(photoBytes); //
              } //
            }, //
          ), //
          pinned: AppPinnedActions( //
            explanation: LocaleKeys.deskFoundItemHint.tr(), //
            primary: AppPrimaryButton( //
              label: LocaleKeys.deskFoundItemSave.tr(), //
              icon: AppIcons.archive, //
              onPressed: () => context.pop(), //
            ), //
          ), //
        ), //
      ), //
    ); //
  }
}
