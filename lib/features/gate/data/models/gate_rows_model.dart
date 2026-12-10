import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/gate_expected_pass_entity.dart';
import '../../domain/entities/gate_inside_counts_entity.dart';
import '../../domain/entities/gate_inside_entry_entity.dart';
import '../../domain/entities/gate_log_event_entity.dart';
import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';

/// JSON → entity for the gate's list calls (their columns are documented).
abstract final class GateRowsModel {
  static GateExpectedPassEntity expectedPass(DataMap json) =>
      GateExpectedPassEntity(
        passId: json.readStringOrDefault('pass_id'),
        kind: json.readStringOrDefault('kind', 'guest'),
        code: json.readStringOrNull('code'),
        unitName: json.readStringOrNull('unit_name'),
        visitorName: json.readStringOrNull('visitor_name'),
        provider: json.readStringOrNull('provider'),
        noteToGuard: json.readStringOrNull('note_to_guard'),
        plateLetters: json.readStringOrNull('plate_letters'),
        plateDigits: json.readStringOrNull('plate_digits'),
        vehicleModel: json.readStringOrNull('vehicle_model'),
        windowStartsAt: json.readLocalDateTimeOrNull('window_starts_at'),
        windowEndsAt: json.readLocalDateTimeOrNull('window_ends_at'),
        expectedAt: json.readLocalDateTimeOrNull('expected_at'),
        isTruck: json.readBoolOrDefault('is_truck'),
      );

  static GateInsideEntryEntity insideEntry(DataMap json) =>
      GateInsideEntryEntity(
        category:
            GateInsideCategory.fromCode(json.readStringOrNull('category')),
        label: json.readStringOrDefault('label'),
        passId: json.readStringOrNull('pass_id'),
        enteredAt: json.readLocalDateTimeOrNull('entered_at'),
        isLate: json.readBoolOrDefault('late'),
      );

  /// `inside_now_counts`: visitors, workers, cars, deliveries, total and
  /// over_time (the people past their time).
  static GateInsideCountsEntity insideCounts(DataMap? json) {
    if (json == null) return const GateInsideCountsEntity();
    int count(String key) => json.readIntOrNull(key) ?? 0;
    return GateInsideCountsEntity(
      visitors: count('visitors'),
      workers: count('workers'),
      cars: count('cars'),
      deliveries: count('deliveries'),
      late: count('over_time'),
    );
  }

  static GateLogEventEntity logEvent(DataMap json) => GateLogEventEntity(
        eventId: json.readStringOrDefault('event_id'),
        occurredAt:
            json.readLocalDateTimeOrNull('occurred_at') ?? DateTime.now(),
        kind: json.readStringOrDefault('kind', 'entry'),
        method: json.readStringOrNull('method'),
        label: json.readStringOrNull('label'),
        unitId: json.readIntOrNull('unit_id'),
        unitName: json.readStringOrNull('unit_name'),
        reasonCode: json.readStringOrNull('reason_code'),
        officerName: json.readStringOrNull('officer_name'),
        isOffline: json.readBoolOrDefault('offline'),
        note: json.readStringOrNull('note'),
      );

  static GateResidentMatchEntity residentMatch(DataMap json) =>
      GateResidentMatchEntity(
        profileId: json.readIntOrNull('profile_id') ?? 0,
        name:
            json.readStringOrNull('name') ?? json.readStringOrDefault('name_e'),
        unitId: json.readIntOrNull('unit_id') ?? 0,
        unitName: json.readStringOrNull('unit_name'),
        role: json.readStringOrNull('role'),
        isPrimary: json.readBoolOrDefault('is_primary'),
        maskedPhone: json.readStringOrNull('phone'),
        household: _people(json['household']),
        passHolders: _people(json['pass_holders']),
      );

  /// household / pass_holders: a list of objects (or names).
  static List<GateLinkedPersonEntity> _people(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map)
          GateLinkedPersonEntity(
            name: Map<String, dynamic>.from(item).findFirstString(
                  const ['name', 'full_name', 'visitor_name', 'label'],
                  maxDepth: 0,
                ) ??
                '',
            line: Map<String, dynamic>.from(item).findFirstString(
              const ['role', 'kind', 'relation', 'line'],
              maxDepth: 0,
            ),
          )
        else if (item != null)
          GateLinkedPersonEntity(name: item.toString()),
    ];
  }

  static GatePendingWalkinEntity pendingWalkin(DataMap json) =>
      GatePendingWalkinEntity(
        requestId: json.readStringOrDefault('request_id'),
        visitorName: json.readStringOrDefault('visitor_name'),
        status: GateWalkinStatus.fromCode(json.readStringOrNull('status')),
        unitId: json.readIntOrNull('unit_id'),
        unitName: json.readStringOrNull('unit_name'),
        hostProfileId: json.readIntOrNull('host_profile_id'),
        createdAt: json.readLocalDateTimeOrNull('created_at'),
        expiresAt: json.readLocalDateTimeOrNull('expires_at'),
        secondsLeft: json.readIntOrNull('seconds_left') ?? 0,
        deliveredAt: json.readLocalDateTimeOrNull('delivered_at'),
        seenAt: json.readLocalDateTimeOrNull('seen_at'),
      );

  static GateRecentPlateEntity recentPlate(DataMap json) =>
      GateRecentPlateEntity(
        letters: json.readStringOrDefault('plate_letters'),
        digits: json.readStringOrDefault('plate_digits'),
        unitName: json.readStringOrNull('unit_name'),
        decision: json.readStringOrNull('decision'),
        lastScannedAt: json.readLocalDateTimeOrNull('last_scanned_at'),
      );

  /// `active_emergency_info`: {emergency_id, kind, place, declared_at,
  /// declared_by_name}, or null when there is none.
  static GateEmergencyEntity? emergency(DataMap? json) {
    final emergencyId = json?.readStringOrNull('emergency_id');
    if (json == null || emergencyId == null) return null;
    return GateEmergencyEntity(
      emergencyId: emergencyId,
      kind: json.readStringOrNull('kind'),
      place: json.readStringOrNull('place'),
      declaredAt: json.readLocalDateTimeOrNull('declared_at'),
      declaredByName: json.readStringOrNull('declared_by_name'),
    );
  }
}
