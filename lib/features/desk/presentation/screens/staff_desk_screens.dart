import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/call_contact.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/location/location_choice.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/entities/desk_lost_item_entity.dart';
import '../../domain/entities/desk_parcel_entity.dart';
import '../../domain/usecases/deliver_parcel.dart';
import '../../domain/usecases/get_desk_home.dart';
import '../../domain/usecases/get_desk_unit_household.dart';
import '../../domain/usecases/get_parcels.dart';
import '../../domain/usecases/get_stored_found_items.dart';
import '../../domain/usecases/log_parcel_call_attempt.dart';
import '../../domain/usecases/register_found_item.dart';
import '../cubit/desk_found_item_cubit.dart';
import '../desk_routes.dart';
import '../helpers/desk_found_item_texts.dart';
import '../widgets/desk_found_item/desk_found_item_body.dart';
import '../widgets/desk_home/desk_home_body.dart';
import '../widgets/desk_lost/desk_lost_body.dart';
import '../widgets/desk_parcel/desk_parcel_body.dart';
import '../widgets/desk_parcels/desk_parcels_body.dart';
import '../widgets/staff_desk_identity/staff_desk_household_sheet_widget.dart';

/// Texts shared by the desk screens with a backend.
abstract final class _DeskTexts {
  static String unit(int unitId) =>
      LocaleKeys.deskBackendUnit.tr(namedArgs: {'id': '$unitId'});

  static String unitOf(DeskParcelRowEntity row) =>
      row.unitName ?? unit(row.unitId);

  static String carrier(String code) => switch (code) {
        'amazon' => LocaleKeys.deskSampleAmazon.tr(),
        'aramex' => LocaleKeys.deskSampleAramex.tr(),
        'bosta' => LocaleKeys.deskSampleBosta.tr(),
        'noon' => LocaleKeys.deskSampleNoon.tr(),
        'dhl' => 'DHL',
        _ => LocaleKeys.deskSampleOther.tr(),
      };

  static String deliveryWay(String code) => switch (code) {
        'staff' => LocaleKeys.deskParcelDeliveryStaff.tr(),
        'courier' => LocaleKeys.deskBackendDeliveryCourier.tr(),
        _ => LocaleKeys.deskBackendDeliveryPickup.tr(),
      };

  /// «منذ ساعتين», «منذ 3 أيام»…
  static String waited(Duration? waitingFor) {
    if (waitingFor == null) return '';
    if (waitingFor.inDays > 0) {
      return LocaleKeys.deskBackendWaitedDays
          .tr(namedArgs: {'count': '${waitingFor.inDays}'});
    }
    if (waitingFor.inHours > 0) {
      return LocaleKeys.deskBackendWaitedHours
          .tr(namedArgs: {'count': '${waitingFor.inHours}'});
    }
    return LocaleKeys.deskBackendWaitedMinutes
        .tr(namedArgs: {'count': '${waitingFor.inMinutes}'});
  }
}

/// The desk home with a backend: `desk_home` and `lost_items`.
class StaffDeskHomeScreen extends StatelessWidget {
  const StaffDeskHomeScreen({super.key});

  static ResultFuture<(DeskHomeSummaryEntity, int)> _load() =>
      StaffCompound.run((compoundId) async {
        final home = await serviceLocator<GetDeskHome>()(compoundId);
        final items = await serviceLocator<GetStoredFoundItems>()(compoundId);
        return home.flatMap(
          (summary) => items.map((stored) => (summary, stored.length)),
        );
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<(DeskHomeSummaryEntity, int)>(
      load: _load,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final (summary, storedCount) = data;
        final stuckId = summary.longestWaitingParcelId;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: DeskHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.deskHomeRoleTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
              'role': LocaleKeys.deskHomeRoleTitle.tr(),
              'post': LocaleKeys.rolesDeskPost.tr(),
            }),
            waitingParcelsCount: summary.waitingCount,
            storedItemsCount: storedCount,
            stuckTitle:
                stuckId == null ? null : LocaleKeys.deskBackendStuckTitle.tr(),
            stuckLine:
                stuckId == null ? null : LocaleKeys.deskBackendStuckLine.tr(),
            stuckSince: '',
            onWaitingParcelsPressed: () => context.go(DeskRoutes.parcels),
            onStoredItemsPressed: () => context.go(DeskRoutes.lost),
            onViewParcelPressed: () => context.go(DeskRoutes.parcels),
            onReceiveParcelPressed: () => context.push(DeskRoutes.newParcel),
            onFoundSomethingPressed: () => context.push(DeskRoutes.foundItem),
          ),
        );
      },
    );
  }
}

class StaffDeskParcelsScreen extends StatelessWidget {
  const StaffDeskParcelsScreen({super.key});

  static ResultFuture<Map<DeskParcelStatus, List<DeskParcelRowEntity>>>
      _loadAll() => StaffCompound.run((compoundId) async {
            final results = await Future.wait([
              for (final status in DeskParcelStatus.values)
                serviceLocator<GetParcels>()(
                    GetParcelsParams(compoundId: compoundId, status: status)),
            ]);
            final lists = <DeskParcelStatus, List<DeskParcelRowEntity>>{};
            for (var i = 0; i < results.length; i++) {
              final failure = results[i].getLeft().toNullable();
              if (failure != null) return Left(failure);
              lists[DeskParcelStatus.values[i]] =
                  results[i].getOrElse((_) => const []);
            }
            return Right(lists);
          });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<Map<DeskParcelStatus, List<DeskParcelRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final status = DeskParcelStatus.values[filterIndex];
            final rows = lists[status] ?? const <DeskParcelRowEntity>[];
            String labelOf(String text, DeskParcelStatus of) =>
                '$text ${ltrIsolate('${(lists[of] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: DeskParcelsBody(
                filters: [
                  labelOf(LocaleKeys.deskParcelsFilterWaiting.tr(),
                      DeskParcelStatus.waiting),
                  labelOf(LocaleKeys.deskParcelsFilterOnTheWay.tr(),
                      DeskParcelStatus.onTheWay),
                  labelOf(LocaleKeys.deskParcelsFilterDelivered.tr(),
                      DeskParcelStatus.delivered),
                ],
                initialFilterIndex: filterIndex,
                emptyLine: LocaleKeys.deskBackendNoParcels.tr(),
                onFilterChanged: context.read<SelectionCubit>().select,
                parcels: [
                  for (final row in rows)
                    DeskParcelEntity(
                      id: row.id,
                      residentName: row.residentName ?? _DeskTexts.unitOf(row),
                      carrier: _DeskTexts.carrier(row.carrier),
                      unit: row.deliveredToName != null
                          ? LocaleKeys.deskBackendDeliveredTo.tr(namedArgs: {
                              'unit': _DeskTexts.unitOf(row),
                              'name': row.deliveredToName!,
                            })
                          : '${_DeskTexts.unitOf(row)} · ${_DeskTexts.deliveryWay(row.deliveryWay)}',
                      receivedAgo: _DeskTexts.waited(row.waitingFor),
                    ),
                ],
                onParcelPressed: (parcel) async {
                  await context.push(
                    DeskRoutes.parcel(parcel.id),
                    extra: rows.firstWhere((row) => row.id == parcel.id),
                  );
                  await reload();
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffDeskParcelScreen extends StatelessWidget {
  const StaffDeskParcelScreen({super.key, required this.parcel});

  final DeskParcelRowEntity parcel;

  @override
  Widget build(BuildContext context) {
    final unit = _DeskTexts.unitOf(parcel);
    final residentName = parcel.residentName ?? unit;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskParcelTitle.tr()),
        body: DeskParcelBody(
          waitingSince: LocaleKeys.deskParcelWaitingSince
              .tr(namedArgs: {'time': _DeskTexts.waited(parcel.waitingFor)}),
          title: _DeskTexts.carrier(parcel.carrier),
          facts: [
            AppInfoLineData(
              icon: AppIcons.house,
              label: LocaleKeys.deskParcelUnit.tr(),
              value: unit,
            ),
            AppInfoLineData(
              icon: AppIcons.truck,
              label: LocaleKeys.deskParcelDelivery.tr(),
              value: _DeskTexts.deliveryWay(parcel.deliveryWay),
            ),
            AppInfoLineData(
              icon: AppIcons.phoneMissed,
              label: LocaleKeys.deskParcelCall.tr(),
              value: LocaleKeys.deskBackendCallAttempts
                  .tr(namedArgs: {'count': '${parcel.callAttempts}'}),
            ),
          ],
          residentLetter: firstLetter(residentName),
          residentName: residentName,
          residentLine: parcel.residentName == null ? '' : unit,
          onCallPressed: () => callContact(context, parcel.residentPhone),
        ),
        pinned: parcel.isDelivered
            ? null
            : AppPinnedActions(
          secondary: parcel.deliveryWay == 'pickup'
              ? AppSecondaryButton(
                  label: LocaleKeys.deskBackendLogCall.tr(),
                  icon: AppIcons.phone,
                  onPressed: isBusy
                      ? null
                      : () => send(
                            () => serviceLocator<LogParcelCallAttempt>()(
                                parcel.id),
                            onSuccess: (_) {
                              context.showAppMessage(
                                  LocaleKeys.deskBackendCallLogged.tr());
                              context.pop();
                            },
                          ),
                )
              : null,
          primary: parcel.deliveryWay == 'pickup'
              ? AppPrimaryButton(
                  label: LocaleKeys.deskBackendDeliverToResident.tr(),
                  icon: AppIcons.packageCheck,
                  isLoading: isBusy,
                  onPressed: () async {
                    final result = await serviceLocator<GetDeskUnitHousehold>()(
                        parcel.unitId);
                    if (!context.mounted) return;
                    result.match(
                      context.showFailureMessage,
                      (members) {
                        if (members.isEmpty) {
                          context.showAppMessage(
                              LocaleKeys.deskBackendNoHouseholdMembers.tr());
                          return;
                        }
                        showAppFloatingSheet<void>(
                          context,
                          builder: (sheetContext) =>
                              StaffDeskHouseholdSheetWidget(
                            members: members,
                            onMemberPicked: (member) {
                              Navigator.pop(sheetContext);
                              send(
                                () => serviceLocator<DeliverParcel>()(
                                  DeliverParcelParams(
                                    parcelId: parcel.id,
                                    toProfileId: member.profileId,
                                  ),
                                ),
                                onSuccess: (_) {
                                  context.showAppMessage(LocaleKeys
                                      .deskBackendParcelDelivered
                                      .tr());
                                  context.go(DeskRoutes.parcels);
                                },
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                )
              : AppPrimaryButton(
                  label: LocaleKeys.deskBackendLogCall.tr(),
                  icon: AppIcons.phone,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<LogParcelCallAttempt>()(parcel.id),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.deskBackendCallLogged.tr());
                      context.pop();
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

/// «المفقودات» with a backend: the stored found items (`lost_items`).
class StaffDeskLostScreen extends StatelessWidget {
  const StaffDeskLostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<DeskFoundItemRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetStoredFoundItems>()(compoundId)),
      hasTabBar: true,
      builder: (context, items, reload) {
        final matchedItems = items.where((item) => item.hasMatch).toList();
        return AppScaffold(
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeskLostBody(
            requestTitle: LocaleKeys.deskBackendMatchesTitle
                .tr(namedArgs: {'count': '${matchedItems.length}'}),
            requestLine: LocaleKeys.deskBackendMatchesLine.tr(),
            onMatchPressed: () {
              final firstMatched = matchedItems.firstOrNull;
              if (firstMatched != null) {
                context.push(
                  DeskRoutes.match(
                      firstMatched.lostReportId ?? firstMatched.id),
                  extra: firstMatched,
                );
              } else {
                context.push(DeskRoutes.verifyIdentity);
              }
            },
            onItemPressed: (entity) {
              final item = items.firstWhere((row) => row.id == entity.id);
              if (item.hasMatch) {
                context.push(
                  DeskRoutes.match(item.lostReportId ?? item.id),
                  extra: item,
                );
              }
            },
            filters: [LocaleKeys.deskLostFilterStored.tr()],
            items: [
              for (final item in items)
                DeskLostItemEntity(
                  id: item.id,
                  icon: AppIcons.archive,
                  title: DeskFoundItemTexts.kind(item.what),
                  line: [
                    item.description,
                    item.foundAtPlace,
                    item.storagePlace,
                  ]
                      .whereType<String>()
                      .where((part) => part.isNotEmpty)
                      .join(' · '),
                  foundWhen: item.hasMatch
                      ? (item.reporterName == null
                          ? LocaleKeys.deskBackendHasMatch.tr()
                          : LocaleKeys.deskBackendMatchOf.tr(
                              namedArgs: {'name': item.reporterName!}))
                      : '',
                ),
            ],
          ),
              if (items.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.archive,
                  title: LocaleKeys.deskBackendNoFoundItems.tr(),
                  line: LocaleKeys.deskBackendNoFoundItemsLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class StaffDeskFoundItemScreen extends StatelessWidget {
  const StaffDeskFoundItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storagePlaces = [
      LocaleKeys.deskFoundItemDrawer1.tr(),
      LocaleKeys.deskFoundItemDrawer2.tr(),
      LocaleKeys.deskFoundItemSafe.tr(),
    ];
    return BlocProvider(
      create: (_) => DeskFoundItemCubit(),
      child: Builder(
        builder: (context) {
          final form = context.read<DeskFoundItemCubit>();
          return AppBackendAction(
            builder: (context, isBusy, send) => AppScaffold(
              backRow:
                  AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()),
              body: DeskFoundItemBody(
                kinds: [
                  for (final code in DeskFoundItemTexts.kindCodes)
                    DeskFoundItemTexts.kind(code),
                ],
                initialKindIndex: form.state.kindIndex,
                initialDescription: '',
                initialPlace: '',
                storagePlaces: storagePlaces,
                initialStorageIndex: form.state.storageIndex,
                onKindChanged: form.selectKind,
                onStorageChanged: form.selectStorage,
                descriptionController: form.descriptionController,
                placeController: form.placeController,
                onPlacePressed: () =>
                    chooseLocationInto(context, form.placeController),
              ),
              pinned: AppPinnedActions(
                explanation: LocaleKeys.deskFoundItemHint.tr(),
                primary: AppPrimaryButton(
                  label: LocaleKeys.deskFoundItemSave.tr(),
                  icon: AppIcons.archive,
                  isLoading: isBusy,
                  onPressed: () {
                    if (form.placeController.text.trim().isEmpty) {
                      context.showAppMessage(
                          LocaleKeys.deskBackendPlaceRequired.tr());
                      return;
                    }
                    send(
                      () => StaffCompound.run(
                        (compoundId) => serviceLocator<RegisterFoundItem>()(
                          RegisterFoundItemParams(
                            compoundId: compoundId,
                            what: DeskFoundItemTexts
                                .kindCodes[form.state.kindIndex],
                            description: form.descriptionController.text,
                            foundAtPlace: form.placeController.text,
                            storagePlace: storagePlaces[form.state.storageIndex],
                          ),
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.deskBackendItemSaved.tr());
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
