import 'package:equatable/equatable.dart';

/// Categories of `inside_now`.
enum GateInsideCategory {
  visitors('visitors'),
  workers('workers'),
  cars('cars'),
  deliveries('deliveries');

  const GateInsideCategory(this.code);

  final String code;

  static GateInsideCategory fromCode(String? value) =>
      GateInsideCategory.values.firstWhere((category) => category.code == value,
          orElse: () => GateInsideCategory.visitors);
}

/// A row of `inside_now`: someone counted as inside the compound now.
class GateInsideEntryEntity extends Equatable {
  const GateInsideEntryEntity({
    required this.category,
    required this.label,
    this.passId,
    this.enteredAt,
    this.isLate = false,
  });

  final GateInsideCategory category;
  final String label;
  final String? passId;
  final DateTime? enteredAt;
  final bool isLate;

  @override
  List<Object?> get props => [category, label, passId, enteredAt, isLate];
}
