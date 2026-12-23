import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/helpers/helper_functions.dart';
import '../../../core/localization/locale_keys.dart';
import '../../../core/theme/app_icons.dart';
import '../../shift/presentation/helpers/shift_time_formatting.dart';
import '../domain/entities/announcement_audience_entity.dart';
import '../domain/entities/announcement_backend_entities.dart';
import '../domain/entities/announcement_detail_entity.dart';
import '../domain/entities/announcement_targets_entity.dart';

const List<String> announcementTypeCodes = ['alert', 'event', 'maintenance'];

const List<String> announcementAudienceKinds = [
  'all',
  'zone',
  'building',
  'owners',
  'tenants',
];

const List<String> announcementWhenKinds = ['now', 'today', 'custom'];

String getAnnouncementTypeText(String typeCode) => switch (typeCode) {
      'alert' => LocaleKeys.announcementsNewAlert.tr(),
      'event' => LocaleKeys.announcementsNewEvent.tr(),
      'maintenance' => LocaleKeys.announcementsNewMaintenance.tr(),
      _ => LocaleKeys.announcementsComposeGeneral.tr(),
    };

IconData getAnnouncementTypeIcon(String typeCode) => switch (typeCode) {
      'alert' => AppIcons.triangleAlert,
      'event' => AppIcons.partyPopper,
      'maintenance' => AppIcons.wrench,
      _ => AppIcons.megaphone,
    };

AnnouncementAudienceEntity getAllResidentsAudience({int memberCount = 0}) =>
    AnnouncementAudienceEntity(
      kind: 'all',
      label: LocaleKeys.announcementsPickAll.tr(),
      memberCount: memberCount,
    );

Map<String, dynamic> getAnnouncementAudienceJson(
        AnnouncementAudienceEntity audience) =>
    {
      'kind': audience.kind,
      if (audience.targetId != null &&
          (audience.kind == 'zone' || audience.kind == 'building'))
        'id': audience.targetId,
      if (audience.kind == 'building' && audience.unitIds.isNotEmpty)
        'unit_ids': audience.unitIds,
    };

String getAnnouncementCoverPath({
  required int compoundId,
  required String fileId,
}) =>
    '$compoundId/announcements/$fileId.jpg';

String? getAnnouncementMissingFieldMessage({
  required String title,
  required String body,
  required DateTime? sendAt,
  required DateTime now,
}) {
  if (title.trim().isEmpty || body.trim().isEmpty) {
    return LocaleKeys.announcementsBackendTypeTitleAndText.tr();
  }
  if (sendAt != null && !sendAt.isAfter(now)) {
    return LocaleKeys.announcementsComposeTimeInPast.tr();
  }
  return null;
}

String getAnnouncementMomentText(DateTime moment, String languageCode) {
  final local = moment.toLocal();
  final now = DateTime.now();
  final isToday = local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  final clock = formatClock(clockOf(local));
  return isToday
      ? LocaleKeys.announcementsWhenTodayAt.tr(namedArgs: {'time': clock})
      : '${dayAndDateOf(local, languageCode)} $clock';
}

String getAnnouncementWhenText({
  required String whenKind,
  required DateTime? sendAt,
  required String languageCode,
}) =>
    whenKind == 'now' || sendAt == null
        ? LocaleKeys.announcementsWhenNow.tr()
        : getAnnouncementMomentText(sendAt, languageCode);

String getAnnouncementWhenTitle(String whenKind) => switch (whenKind) {
      'today' => LocaleKeys.announcementsWhenToday.tr(),
      'custom' => LocaleKeys.announcementsWhenCustom.tr(),
      _ => LocaleKeys.announcementsWhenNow.tr(),
    };

String getAnnouncementWhenLine(String whenKind) => switch (whenKind) {
      'today' => LocaleKeys.announcementsWhenTodayLine.tr(),
      'custom' => LocaleKeys.announcementsWhenCustomLine.tr(),
      _ => LocaleKeys.announcementsWhenNowLine.tr(),
    };

IconData getAnnouncementWhenIcon(String whenKind) => switch (whenKind) {
      'today' => AppIcons.clock,
      'custom' => AppIcons.calendar,
      _ => AppIcons.send,
    };

DateTime getAnnouncementSendAt({
  required DateTime day,
  required TimeOfDay time,
}) =>
    DateTime(day.year, day.month, day.day, time.hour, time.minute);

String getMembersCountText(int count) => LocaleKeys.announcementsPickCount
    .tr(namedArgs: {'count': ltrIsolate('$count')});

String getAudienceKindTitle(String kind) => switch (kind) {
      'zone' => LocaleKeys.announcementsPickZone.tr(),
      'building' => LocaleKeys.announcementsPickBuilding.tr(),
      'owners' => LocaleKeys.announcementsPickOwners.tr(),
      'tenants' => LocaleKeys.announcementsPickTenants.tr(),
      _ => LocaleKeys.announcementsPickAll.tr(),
    };

IconData getAudienceKindIcon(String kind) => switch (kind) {
      'zone' => AppIcons.map,
      'building' => AppIcons.building,
      'owners' => AppIcons.keyRound,
      'tenants' => AppIcons.user,
      _ => AppIcons.users,
    };

String getAudienceKindLine(String kind, AnnouncementTargetsEntity targets) =>
    switch (kind) {
      'zone' => LocaleKeys.announcementsAudienceAreaLine.tr(),
      'building' => LocaleKeys.announcementsAudienceBuildingLine.tr(),
      'owners' => getMembersCountText(targets.ownersCount),
      'tenants' => getMembersCountText(targets.tenantsCount),
      _ => getMembersCountText(targets.allCount),
    };

String getZoneName(AnnouncementZoneTargetEntity zone, String languageCode) =>
    getLocalizedName(
        nameAr: zone.nameAr, nameEn: zone.nameEn, languageCode: languageCode);

String getLocalizedName({
  required String? nameAr,
  required String? nameEn,
  required String languageCode,
}) {
  final arabic = nameAr ?? '';
  final english = nameEn ?? '';
  return languageCode == 'en'
      ? (english.isNotEmpty ? english : arabic)
      : (arabic.isNotEmpty ? arabic : english);
}

String getZoneLine(AnnouncementZoneTargetEntity zone) =>
    LocaleKeys.announcementsPickZoneLine.tr(namedArgs: {
      'buildings': ltrIsolate('${zone.buildingCount}'),
      'count': ltrIsolate('${zone.memberCount}'),
    });

String getBuildingName(String number) =>
    LocaleKeys.announcementsPickBuildingName.tr(namedArgs: {'number': number});

String getBuildingLine(
        AnnouncementBuildingTargetEntity building, String languageCode) =>
    LocaleKeys.announcementsPickBuildingLine.tr(namedArgs: {
      'zone': getLocalizedName(
          nameAr: building.zoneNameAr,
          nameEn: building.zoneNameEn,
          languageCode: languageCode),
      'count': ltrIsolate('${building.memberCount}'),
    });

String getUnitLine(AnnouncementUnitTargetEntity unit) =>
    LocaleKeys.announcementsPickUnitLine
        .tr(namedArgs: {'count': ltrIsolate('${unit.memberCount}')});

List<AnnouncementUnitTargetEntity> getVisibleUnits(
  List<AnnouncementUnitTargetEntity> units,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return units;
  return [
    for (final unit in units)
      if (unit.name.toLowerCase().contains(text)) unit,
  ];
}

AnnouncementBuildingTargetEntity? getBuildingOf(
  AnnouncementTargetsEntity targets,
  int? buildingId,
) {
  for (final building in targets.buildings) {
    if (building.id == buildingId) return building;
  }
  return null;
}

AnnouncementZoneTargetEntity? getZoneOf(
  AnnouncementTargetsEntity targets,
  int? zoneId,
) {
  for (final zone in targets.zones) {
    if (zone.id == zoneId) return zone;
  }
  return null;
}

List<int> getToggledUnitIds(List<int> unitIds, int unitId) => [
      for (final id in unitIds)
        if (id != unitId) id,
      if (!unitIds.contains(unitId)) unitId,
    ];

AnnouncementAudienceEntity? getPickedAudience({
  required AnnouncementTargetsEntity targets,
  required String kind,
  required int? zoneId,
  required int? buildingId,
  required List<int> unitIds,
  required String languageCode,
}) {
  switch (kind) {
    case 'zone':
      final zone = getZoneOf(targets, zoneId);
      if (zone == null) return null;
      return AnnouncementAudienceEntity(
        kind: 'zone',
        targetId: zone.id,
        label: getZoneName(zone, languageCode),
        memberCount: zone.memberCount,
      );
    case 'building':
      final building = getBuildingOf(targets, buildingId);
      if (building == null) return null;
      final name = getBuildingName(building.number);
      final isWholeBuilding =
          unitIds.isEmpty || unitIds.length == building.units.length;
      return AnnouncementAudienceEntity(
        kind: 'building',
        targetId: building.id,
        unitIds: isWholeBuilding ? const [] : unitIds,
        label: isWholeBuilding
            ? name
            : LocaleKeys.announcementsPickUnitsChosen.tr(namedArgs: {
                'building': name,
                'count': ltrIsolate('${unitIds.length}'),
              }),
        memberCount: isWholeBuilding
            ? building.memberCount
            : building.units
                .where((unit) => unitIds.contains(unit.id))
                .fold(0, (sum, unit) => sum + unit.memberCount),
      );
    case 'owners':
      return AnnouncementAudienceEntity(
        kind: 'owners',
        label: LocaleKeys.announcementsPickOwners.tr(),
        memberCount: targets.ownersCount,
      );
    case 'tenants':
      return AnnouncementAudienceEntity(
        kind: 'tenants',
        label: LocaleKeys.announcementsPickTenants.tr(),
        memberCount: targets.tenantsCount,
      );
    default:
      return getAllResidentsAudience(memberCount: targets.allCount);
  }
}

String getAnnouncementSubject(
        AnnouncementDetailEntity detail, String languageCode) =>
    getLocalizedName(
        nameAr: detail.subjectAr,
        nameEn: detail.subjectEn,
        languageCode: languageCode);

String getAnnouncementBody(
        AnnouncementDetailEntity detail, String languageCode) =>
    getLocalizedName(
        nameAr: detail.bodyAr,
        nameEn: detail.bodyEn,
        languageCode: languageCode);

String getAnnouncementStatusText(String status) => switch (status) {
      'published' => LocaleKeys.announcementsDetailPublished.tr(),
      'scheduled' => LocaleKeys.announcementsDetailScheduled.tr(),
      _ => LocaleKeys.announcementsDetailDraft.tr(),
    };

String getAnnouncementAudienceText(
    AnnouncementDetailEntity detail, String languageCode) {
  switch (detail.audienceKind) {
    case 'zone':
      return getLocalizedName(
          nameAr: detail.zoneNameAr,
          nameEn: detail.zoneNameEn,
          languageCode: languageCode);
    case 'building':
      final name = getBuildingName(detail.buildingNumber ?? '');
      return detail.unitNames.isEmpty
          ? name
          : '$name: ${detail.unitNames.join('، ')}';
    default:
      return getAudienceKindTitle(detail.audienceKind);
  }
}

bool getIsAnnouncementPublished(AnnouncementDetailEntity detail) =>
    detail.status == 'published';

double getAnnouncementReadShare(AnnouncementDetailEntity detail) =>
    detail.recipientCount == 0
        ? 0
        : (detail.readCount / detail.recipientCount).clamp(0, 1).toDouble();

String getAnnouncementReadsText(AnnouncementDetailEntity detail) =>
    LocaleKeys.announcementsDetailReadsLine.tr(namedArgs: {
      'read': ltrIsolate('${detail.readCount}'),
      'total': ltrIsolate('${detail.recipientCount}'),
    });

String getAnnouncementReaderName(
        AnnouncementReaderEntity reader, String languageCode) =>
    getLocalizedName(
        nameAr: reader.nameAr,
        nameEn: reader.nameEn,
        languageCode: languageCode);

int getTotalReads(List<AnnouncementRowEntity> rows) =>
    rows.fold(0, (sum, row) => sum + row.readCount);

int getTotalRecipients(List<AnnouncementRowEntity> rows) =>
    rows.fold(0, (sum, row) => sum + row.recipientCount);

double getReadShare({required int reads, required int recipients}) =>
    recipients == 0 ? 0 : (reads / recipients).clamp(0, 1).toDouble();

String getReadPercentText({required int reads, required int recipients}) =>
    ltrIsolate(
        '${(getReadShare(reads: reads, recipients: recipients) * 100).round()}%');

String getReadsOfTotalText({required int reads, required int recipients}) =>
    LocaleKeys.announcementsDetailReadsLine.tr(namedArgs: {
      'read': ltrIsolate('$reads'),
      'total': ltrIsolate('$recipients'),
    });
