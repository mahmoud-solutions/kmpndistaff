import '../domain/entities/desk_backend_entities.dart';
import '../domain/entities/desk_lost_report_entity.dart';

List<DeskFoundItemRowEntity> getUniqueFoundItems(
    List<DeskFoundItemRowEntity> items) {
  final seenIds = <String>{};
  return [
    for (final item in items)
      if (seenIds.add(item.id)) item,
  ];
}

String getJoinedText(List<String?> parts) => parts
    .whereType<String>()
    .where((part) => part.trim().isNotEmpty)
    .join(' · ');

String getFoundItemLine(DeskFoundItemRowEntity item) =>
    getJoinedText([item.description, item.foundAtPlace, item.storagePlace]);

String getLostReportOwnerText(DeskLostReportEntity report) =>
    getJoinedText([report.reporterName, report.unitName]);

String getLostReportDateText(DateTime? lostOn) =>
    lostOn == null ? '' : '${lostOn.day}/${lostOn.month}';

String getLostReportLine(DeskLostReportEntity report) => getJoinedText([
      report.description,
      report.lostAround,
      getLostReportDateText(report.lostOn),
    ]);

List<DeskLostReportEntity> getLikelyLostReports(
        List<DeskLostReportEntity> reports) =>
    reports.where((report) => report.isLikelyMatch).toList();

List<DeskLostReportEntity> getShownLostReports({
  required List<DeskLostReportEntity> reports,
  required bool isLikelyOnly,
}) =>
    isLikelyOnly ? getLikelyLostReports(reports) : reports;

bool getDefaultIsLikelyOnly(List<DeskLostReportEntity> reports) =>
    reports.any((report) => report.isLikelyMatch);
