import 'package:easy_localization/easy_localization.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/utils/json_x.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/residents_inbox_item_entity.dart';
import '../../domain/entities/residents_inbox_kind.dart';
import '../../domain/usecases/get_residents_inbox.dart';

/// Shared reads and texts of the resident-services screens.
abstract final class ResidentsBackend {
  static ResultFuture<List<ResidentsInboxRowEntity>> loadInbox() =>
      StaffCompound.run(
          (compoundId) => serviceLocator<GetResidentsInbox>()(compoundId));

  /// One inbox row (for its summary and version).
  static ResultFuture<ResidentsInboxRowEntity> loadInboxRow(String id) async {
    final result = await loadInbox();
    return result.flatMap((rows) {
      for (final row in rows) {
        if (row.id == id) return Right(row);
      }
      return Left(const NotFoundFailure());
    });
  }

  static const Set<String> shownInboxKinds = {
    'registration',
    'tenant_request',
    'household_member',
    'listing',
  };

  static String? occupancyLabel(String? code) => switch (code) {
        'occupied' => LocaleKeys.residentsUnitsOccupied.tr(),
        'rented' => LocaleKeys.residentsUnitsRented.tr(),
        'vacant' => LocaleKeys.residentsUnitsVacant.tr(),
        _ => null,
      };

  static String roleLabel(String? code) => switch (code) {
        'owner_occupier' => LocaleKeys.residentsBackendRoleOwnerOccupier.tr(),
        'owner_landlord' => LocaleKeys.residentsBackendRoleOwnerLandlord.tr(),
        'tenant' => LocaleKeys.residentsBackendRoleTenant.tr(),
        'household_adult' => LocaleKeys.residentsBackendRoleHouseholdAdult.tr(),
        'household_junior' =>
          LocaleKeys.residentsBackendRoleHouseholdJunior.tr(),
        _ => '',
      };

  static ResidentsInboxKind kindOf(String code) => switch (code) {
        'tenant_request' || 'tenant' => ResidentsInboxKind.tenantRequest,
        'listing' || 'ad' || 'classified' => ResidentsInboxKind.classifiedAd,
        'lost_card' || 'card' || 'credential' => ResidentsInboxKind.lostCard,
        _ => ResidentsInboxKind.registration,
      };

  static ResidentsInboxItemEntity itemOf(ResidentsInboxRowEntity row) {
    final kind = kindOf(row.kind);
    final createdAt = row.createdAt;
    final kindLabel = row.kind == 'household_member'
        ? LocaleKeys.residentsBackendKindHousehold.tr()
        : switch (kind) {
            ResidentsInboxKind.registration =>
              LocaleKeys.residentsBackendKindRegistration.tr(),
            ResidentsInboxKind.classifiedAd =>
              LocaleKeys.residentsBackendKindListing.tr(),
            ResidentsInboxKind.lostCard =>
              LocaleKeys.residentsBackendKindCard.tr(),
            ResidentsInboxKind.tenantRequest =>
              LocaleKeys.residentsBackendKindTenant.tr(),
          };
    return ResidentsInboxItemEntity(
      id: row.id,
      kind: kind,
      icon: switch (kind) {
        ResidentsInboxKind.registration => AppIcons.userPlus,
        ResidentsInboxKind.classifiedAd => AppIcons.tag,
        ResidentsInboxKind.lostCard => AppIcons.creditCard,
        ResidentsInboxKind.tenantRequest => AppIcons.keyRound,
      },
      title: row.title ??
          row.summary.readStringOrNull('name') ??
          row.summary.readStringOrNull('tenant_name') ??
          row.summary.readStringOrNull('accepted_by_name') ??
          kindLabel,
      line: [kindLabel, row.summary.readStringOrNull('unit_name')]
          .whereType<String>()
          .join(' · '),
      time: createdAt == null ? '' : clockOf(createdAt),
    );
  }
}
