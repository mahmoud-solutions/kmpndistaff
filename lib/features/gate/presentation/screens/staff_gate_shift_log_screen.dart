import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_log_event_entity.dart';
import '../../domain/entities/gate_visit_entity.dart';
import '../../domain/usecases/get_gate_log.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_backend_texts.dart';
import '../widgets/gate_shift_log/gate_shift_log_body.dart';

/// «سجل الوردية» with a backend: `gate_log` of the gate since the shift
/// started (or since midnight), newest first.
class StaffGateShiftLogScreen extends StatelessWidget {
  const StaffGateShiftLogScreen({super.key});

  static DateTime get _from {
    final started = GateBackendContext.shiftStartedAt;
    if (started != null) return started;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static GateVisitEntity _visitOf(GateLogEventEntity event) {
    final title = event.label ?? event.unitName ?? '';
    final subtitle = event.isRefusal
        ? GateBackendTexts.reason(event.reasonCode)
        : [event.unitName, event.officerName].whereType<String>().join('، ');
    return GateVisitEntity(
      icon: event.isRefusal
          ? AppIcons.ban
          : event.method == 'plate'
              ? AppIcons.car
              : AppIcons.logIn,
      title: title,
      subtitle: subtitle,
      time: clockOf(event.occurredAt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final from = _from;
    return AppLoadView<List<GateLogEventEntity>>(
      load: () => GateBackendContext.withGate(
        (gateId) => serviceLocator<GetGateLog>()(
          GetGateLogParams(gateId: gateId, from: from, to: DateTime.now()),
        ),
      ),
      hasTabBar: true,
      builder: (context, events, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GateShiftLogBody(
              entriesCount: events.where((event) => !event.isRefusal).length,
              refusalsCount: events.where((event) => event.isRefusal).length,
              shiftStartTime: clockOf(from),
              filters: [
                LocaleKeys.commonAll.tr(),
                LocaleKeys.gateLogFilterEntries.tr(),
                LocaleKeys.gateLogFilterRefusals.tr(),
                LocaleKeys.gateLogFilterManual.tr(),
              ],
              entries: [for (final event in events) _visitOf(event)],
            ),
            if (events.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.history,
                title: LocaleKeys.gateBackendEmptyLog.tr(),
                line: LocaleKeys.gateBackendEmptyLogLine.tr(),
              ),
          ],
        ),
      ),
    );
  }
}
