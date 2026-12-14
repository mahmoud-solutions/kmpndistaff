import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/pick_photo.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/location/location_choice.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/usecases/report_fault.dart';
import '../backend/tech_backend_texts.dart';
import '../cubit/tech_fault_cubit.dart';
import '../widgets/tech_fault/tech_fault_body.dart';

class StaffTechFaultScreen extends StatelessWidget {
  const StaffTechFaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TechFaultCubit(),
      child: BlocBuilder<TechFaultCubit, TechFaultState>(
        builder: (context, form) {
          final cubit = context.read<TechFaultCubit>();
          return AppBackendAction(
            builder: (context, isBusy, send) => AppScaffold(
              backRow: AppBackRow(title: LocaleKeys.techFaultTitle.tr()),
              body: TechFaultBody(
                types: [
                  LocaleKeys.techFaultPipes.tr(),
                  LocaleKeys.techFaultElectricity.tr(),
                  LocaleKeys.techFaultDamage.tr(),
                ],
                initialPlace: '',
                onTypeChanged: cubit.selectType,
                placeController: cubit.placeController,
                onPlacePressed: () async {
                  final picked =
                      await chooseLocation(context, initial: form.location);
                  if (picked != null) cubit.setLocation(picked);
                },
                descriptionController: cubit.descriptionController,
                onUrgentChanged: cubit.setUrgent,
                photoAttached: form.photo != null,
                onAddPhotoPressed: () async {
                  final photo = await attachPhoto(context);
                  if (photo != null) cubit.setPhoto(photo);
                },
              ),
              pinned: AppPinnedActions(
                explanation: LocaleKeys.techFaultHint.tr(),
                primary: AppPrimaryButton(
                  label: LocaleKeys.techFaultSend.tr(),
                  icon: AppIcons.send,
                  isLoading: isBusy,
                  onPressed: () {
                    final place = cubit.placeController.text.trim();
                    final description =
                        cubit.descriptionController.text.trim();
                    if (place.isEmpty || description.isEmpty) {
                      context
                          .showAppMessage(LocaleKeys.techBackendTypeFault.tr());
                      return;
                    }
                    send(
                      () => StaffCompound.run(
                        (compoundId) => serviceLocator<ReportFault>()(
                          ReportFaultParams(
                            compoundId: compoundId,
                            trade: TechBackendTexts.faultTrades[form.typeIndex],
                            place: place,
                            description: description,
                            urgent: form.isUrgent,
                            photo: form.photo,
                            latitude: form.location?.latitude,
                            longitude: form.location?.longitude,
                          ),
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.techBackendFaultSent.tr());
                        context.pop();
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
