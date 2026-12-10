import 'package:equatable/equatable.dart';

/// `inside_now_counts`: totals for the board's header and chips.
class GateInsideCountsEntity extends Equatable {
  const GateInsideCountsEntity({
    this.visitors = 0,
    this.workers = 0,
    this.cars = 0,
    this.deliveries = 0,
    this.late = 0,
  });

  final int visitors;
  final int workers;
  final int cars;
  final int deliveries;

  /// Visitors past their time.
  final int late;

  int get total => visitors + workers + cars + deliveries;

  @override
  List<Object?> get props => [visitors, workers, cars, deliveries, late];
}
