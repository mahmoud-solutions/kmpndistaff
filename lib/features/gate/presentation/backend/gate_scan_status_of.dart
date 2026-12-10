import '../../domain/entities/gate_scan_decision.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/entities/gate_scan_status.dart';

/// Which of the designed result cards fits the server's decision.
GateScanStatus gateScanStatusOf(GateScanOutcomeEntity outcome) {
  if (outcome.isLockdown) return GateScanStatus.lockdown;
  return switch (outcome.decision) {
    GateScanDecision.residentLogged => GateScanStatus.resident,
    GateScanDecision.refused => GateScanStatus.refused,
    GateScanDecision.valid ||
    GateScanDecision.needsDecision =>
      outcome.isWorker ? GateScanStatus.worker : GateScanStatus.allowed,
  };
}
