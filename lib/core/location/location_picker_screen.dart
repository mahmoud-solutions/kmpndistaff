import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../widgets/app_back_row.dart';
import '../widgets/app_messages.dart';
import '../widgets/app_pinned_actions.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_round_icon_button.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/app_text_field.dart';
import 'location_choice.dart';
import 'location_picker_cubit.dart';
import 'location_service.dart';
import 'picked_location.dart';

Future<PickedLocation?> pickLocation(
  BuildContext context, {
  PickedLocation? initial,
}) =>
    Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initial: initial),
      ),
    );

class LocationPickerScreen extends StatelessWidget {
  const LocationPickerScreen({super.key, this.initial});

  final PickedLocation? initial;

  static String _noticeText(LocationPickerNotice notice) => switch (notice) {
        LocationPickerNotice.notFound =>
          LocaleKeys.locationPickerNotFound.tr(),
        LocationPickerNotice.serviceOff =>
          LocaleKeys.locationPickerServiceOff.tr(),
        LocationPickerNotice.denied => LocaleKeys.locationPickerDenied.tr(),
        LocationPickerNotice.deniedForever =>
          LocaleKeys.locationPickerDeniedForever.tr(),
        LocationPickerNotice.failed => LocaleKeys.locationPickerFailed.tr(),
        LocationPickerNotice.none => '',
      };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocationPickerCubit(initial: initial),
      child: BlocConsumer<LocationPickerCubit, LocationPickerState>(
        listenWhen: (before, after) => before.noticeCount != after.noticeCount,
        listener: (context, state) {
          final outcome = switch (state.notice) {
            LocationPickerNotice.serviceOff =>
              CurrentLocationOutcome.serviceOff,
            LocationPickerNotice.denied => CurrentLocationOutcome.denied,
            LocationPickerNotice.deniedForever =>
              CurrentLocationOutcome.deniedForever,
            _ => null,
          };
          if (outcome == null) {
            context.showAppMessage(_noticeText(state.notice));
          } else {
            showLocationAccessSheet(context, outcome);
          }
        },
        builder: (context, state) {
          final cubit = context.read<LocationPickerCubit>();
          final palette = context.palette;
          final explanation = state.isResolving
              ? LocaleKeys.locationPickerResolving.tr()
              : (state.label ?? LocaleKeys.locationPickerNoAddress.tr());
          return AppScaffold(
            isScrollable: false,
            backRow: AppBackRow(title: LocaleKeys.locationPickerTitle.tr()),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: AppSpace.screenHorizontal,
                  child: Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          icon: AppIcons.search,
                          hint: LocaleKeys.locationPickerSearchHint.tr(),
                          controller: cubit.searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => cubit.search(),
                        ),
                      ),
                      Gap.w8,
                      AppRoundIconButton(
                        icon: AppIcons.arrowLeft,
                        semanticLabel: LocaleKeys.locationPickerSearch.tr(),
                        isFilled: true,
                        onPressed: state.isSearching ? null : cubit.search,
                      ),
                    ],
                  ),
                ),
                Gap.h12,
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: state.center,
                          zoom: LocationPickerCubit.zoom,
                        ),
                        onMapCreated: cubit.attachMap,
                        onCameraMove: cubit.onCameraMove,
                        onCameraIdle: cubit.onCameraIdle,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                        compassEnabled: false,
                      ),
                      IgnorePointer(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: AppSpace.s40),
                          child: Icon(
                            AppIcons.mapPin,
                            size: AppSpace.s40,
                            color: palette.text,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        end: AppSpace.screenSide,
                        bottom: AppSpace.screenSide,
                        child: AppRoundIconButton(
                          icon: AppIcons.locateFixed,
                          semanticLabel:
                              LocaleKeys.locationPickerMyLocation.tr(),
                          isFilled: true,
                          onPressed: state.isLocating
                              ? null
                              : cubit.useCurrentLocation,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: explanation,
              primary: AppPrimaryButton(
                label: LocaleKeys.locationPickerConfirm.tr(),
                icon: AppIcons.check,
                onPressed: state.isResolving
                    ? null
                    : () => Navigator.of(context).pop(
                          cubit.picked(
                              LocaleKeys.locationPickerPinnedPlace.tr()),
                        ),
              ),
            ),
          );
        },
      ),
    );
  }
}
