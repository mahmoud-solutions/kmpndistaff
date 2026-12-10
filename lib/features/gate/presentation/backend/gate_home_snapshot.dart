import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../notifications/domain/usecases/get_unread_notification_count.dart';
import '../../domain/entities/gate_inside_counts_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/usecases/get_active_emergency.dart';
import '../../domain/usecases/get_expected_arrivals.dart';
import '../../domain/usecases/get_inside_now_counts.dart';
import '../../domain/usecases/get_pending_walkins.dart';
import 'gate_backend_context.dart';

/// What the gate home shows: the two lime figures and the walk-ins
/// waiting for a resident's answer.
class GateHomeSnapshot extends Equatable {
  const GateHomeSnapshot({
    required this.insideCounts,
    required this.expectedWithinHour,
    required this.waitingWalkins,
    this.emergency,
    this.unreadNotificationsCount = 0,
  });

  final GateInsideCountsEntity insideCounts;
  final int expectedWithinHour;
  final List<GatePendingWalkinEntity> waitingWalkins;

  /// The compound emergency, if one is active.
  final GateEmergencyEntity? emergency;
  final int unreadNotificationsCount;

  @override
  List<Object?> get props => [
        insideCounts,
        expectedWithinHour,
        waitingWalkins,
        emergency,
        unreadNotificationsCount,
      ];
}

/// Reads the three parts at once; the walk-ins need the gate of the shift.
ResultFuture<GateHomeSnapshot> loadGateHomeSnapshot() =>
    GateBackendContext.withCompound((compoundId) async {
      final countsFuture = serviceLocator<GetInsideNowCounts>()(compoundId);
      final expectedFuture = serviceLocator<GetExpectedArrivals>()(compoundId);
      final gateId = GateBackendContext.gateId;
      final ResultFuture<List<GatePendingWalkinEntity>> walkinsFuture =
          gateId == null
              ? Future.value(const Right([]))
              : serviceLocator<GetPendingWalkins>()(gateId);
      final emergencyFuture = serviceLocator<GetActiveEmergency>()(compoundId);
      final unreadFuture =
          serviceLocator<GetUnreadNotificationCount>()(const NoParams());
      final counts = await countsFuture;
      final expected = await expectedFuture;
      final walkins = await walkinsFuture;
      final emergency = await emergencyFuture;
      final unread = await unreadFuture;
      final failure = counts.getLeft().toNullable() ??
          expected.getLeft().toNullable() ??
          walkins.getLeft().toNullable();
      if (failure != null) return Left(failure);
      final now = DateTime.now();
      final inOneHour = now.add(const Duration(hours: 1));
      final expectedSoon = expected.getOrElse((_) => const []).where((pass) {
        final at = pass.expectedAt ?? pass.windowStartsAt;
        return at != null && !at.isAfter(inOneHour);
      }).length;
      return Right(GateHomeSnapshot(
        insideCounts: counts.getOrElse((_) => const GateInsideCountsEntity()),
        expectedWithinHour: expectedSoon,
        waitingWalkins: walkins
            .getOrElse((_) => const [])
            .where((walkin) => walkin.status.isWaiting)
            .toList(growable: false),
        // The emergency banner is extra: its failure does not hide the home.
        emergency: emergency.getOrElse((_) => null),
        unreadNotificationsCount: unread.getOrElse((_) => 0),
      ));
    });
