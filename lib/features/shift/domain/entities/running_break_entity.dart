import 'package:equatable/equatable.dart';

import 'break_kind.dart';

/// A break in progress (`ops.breaks`). While it runs the staff member is
/// off duty: the gate cannot admit anyone.
class RunningBreakEntity extends Equatable {
  const RunningBreakEntity({
    required this.breakId,
    required this.kind,
    this.startedAt,
    this.endsAt,
  });

  final String breakId;
  final BreakKind kind;
  final DateTime? startedAt;
  final DateTime? endsAt;

  @override
  List<Object?> get props => [breakId, kind, startedAt, endsAt];
}
