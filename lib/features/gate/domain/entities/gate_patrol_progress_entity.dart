import 'package:equatable/equatable.dart';

/// A patrol run in progress (`my_patrol`): how many points are done and the
/// next one to walk to.
class GatePatrolProgressEntity extends Equatable {
  const GatePatrolProgressEntity({
    required this.runId,
    required this.doneCount,
    required this.totalCount,
    this.nextPointName,
    this.nextPointCheck,
  });

  final String runId;
  final int doneCount;
  final int totalCount;

  /// Null once every point of the route was scanned.
  final String? nextPointName;
  final String? nextPointCheck;

  bool get isFinished => nextPointName == null;

  @override
  List<Object?> get props =>
      [runId, doneCount, totalCount, nextPointName, nextPointCheck];
}
