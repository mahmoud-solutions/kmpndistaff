import 'finance_backend_entities.dart';
import 'finance_unit_targets_entity.dart';

class FinanceIssueFormEntity {
  const FinanceIssueFormEntity({
    required this.period,
    required this.feeType,
    required this.dueOn,
    this.isAllOwners = true,
    this.buildings = const [],
    this.buildingId,
    this.unitIds = const [],
    this.query = '',
    this.preview,
    this.isPreviewLoading = false,
  });

  final String period;
  final String feeType;
  final DateTime dueOn;
  final bool isAllOwners;
  final List<FinanceBuildingTargetEntity> buildings;
  final int? buildingId;
  final List<int> unitIds;
  final String query;
  final FinanceInvoicePreviewEntity? preview;
  final bool isPreviewLoading;

  FinanceIssueFormEntity copyWith({
    String? period,
    String? feeType,
    DateTime? dueOn,
    bool? isAllOwners,
    List<FinanceBuildingTargetEntity>? buildings,
    int? buildingId,
    bool clearBuilding = false,
    List<int>? unitIds,
    String? query,
    FinanceInvoicePreviewEntity? preview,
    bool clearPreview = false,
    bool? isPreviewLoading,
  }) =>
      FinanceIssueFormEntity(
        period: period ?? this.period,
        feeType: feeType ?? this.feeType,
        dueOn: dueOn ?? this.dueOn,
        isAllOwners: isAllOwners ?? this.isAllOwners,
        buildings: buildings ?? this.buildings,
        buildingId: clearBuilding ? null : (buildingId ?? this.buildingId),
        unitIds: unitIds ?? this.unitIds,
        query: query ?? this.query,
        preview: clearPreview ? null : (preview ?? this.preview),
        isPreviewLoading: isPreviewLoading ?? this.isPreviewLoading,
      );
}
