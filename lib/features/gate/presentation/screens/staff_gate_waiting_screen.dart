import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/load_cubit.dart';
import '../../../../core/presentation/load_state.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_resident_answer.dart';
import '../../domain/entities/gate_visit_request_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/usecases/cancel_walkin.dart';
import '../../domain/usecases/get_pending_walkins.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_walkin_answer.dart';
import '../backend/gate_walkin_session.dart';
import '../gate_routes.dart';
import '../widgets/gate_waiting/gate_waiting_actions_widget.dart';
import '../widgets/gate_waiting/gate_waiting_body.dart';

/// Waiting for the resident with a backend: reads `pending_walkins` every
/// 3 seconds. That list holds only the requests still waiting, so when the
/// request leaves it the answer is read from `gate_log` (see
/// [GateWalkinAnswer]). A timeout is never an admit.
class StaffGateWaitingScreen extends StatefulWidget {
  const StaffGateWaitingScreen({super.key, required this.session});

  final GateWalkinSession session;

  /// `walkin_answer_seconds` default.
  static const int answerSeconds = 78;

  @override
  State<StaffGateWaitingScreen> createState() => _StaffGateWaitingScreenState();
}

class _StaffGateWaitingScreenState extends State<StaffGateWaitingScreen> {
  bool _hasLeft = false;

  /// The request was sent just before this screen opened.
  final DateTime _sentAt = DateTime.now();

  /// When the server will time the request out, from its `seconds_left`
  /// (the server's clock, not the phone's).
  late DateTime _timesOutAt = _sentAt
      .add(const Duration(seconds: StaffGateWaitingScreen.answerSeconds));

  /// A request that leaves the list this close to its timeout timed out.
  static const Duration _timeoutMargin = Duration(seconds: 5);

  bool _isReadingAnswer = false;
  bool _isCancelling = false;

  GateVisitRequestEntity get _request {
    final session = widget.session;
    return GateVisitRequestEntity(
      visitorLetter: firstLetter(session.visitorName),
      visitorName: session.visitorName,
      visitorLine: session.resident.unitName ?? '',
      residentName: session.resident.name,
      residentPhone:
          session.request.hostPhone ?? session.resident.maskedPhone ?? '',
      unit: session.resident.unitName ?? '',
      note: session.note ?? '',
    );
  }

  void _openAnswer(GateResidentAnswer answer) {
    if (_hasLeft || !mounted) return;
    _hasLeft = true;
    context.pushReplacement(
      GateRoutes.residentAnswer(answer),
      extra: widget.session,
    );
  }

  void _onWalkinsRead(
    BuildContext context,
    LoadState<List<GatePendingWalkinEntity>> state,
  ) {
    if (state.status != LoadStatus.ready ||
        _hasLeft ||
        _isReadingAnswer ||
        _isCancelling) {
      return;
    }
    final requestId = widget.session.request.requestId;
    for (final walkin in state.data ?? const <GatePendingWalkinEntity>[]) {
      if (walkin.requestId == requestId) {
        _timesOutAt = DateTime.now().add(Duration(seconds: walkin.secondsLeft));
        return;
      }
    }
    _readAnswer();
  }

  /// The request is no longer waiting: it timed out or was answered.
  Future<void> _readAnswer() async {
    if (!DateTime.now().isBefore(_timesOutAt.subtract(_timeoutMargin))) {
      _openAnswer(GateResidentAnswer.noAnswer);
      return;
    }
    _isReadingAnswer = true;
    final result = await GateWalkinAnswer.read(
      unitId: widget.session.resident.unitId,
      sentAt: _sentAt,
    );
    _isReadingAnswer = false;
    if (!mounted || _isCancelling) return;
    // A failed read is tried again with the next list.
    result.match((_) {}, _openAnswer);
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return BlocProvider(
      create: (_) => LoadCubit<List<GatePendingWalkinEntity>>(
        () => GateBackendContext.withGate(
            (gateId) => serviceLocator<GetPendingWalkins>()(gateId)),
        refreshEvery: const Duration(seconds: 3),
      )..load(),
      child: BlocListener<LoadCubit<List<GatePendingWalkinEntity>>,
          LoadState<List<GatePendingWalkinEntity>>>(
        listener: _onWalkinsRead,
        child: AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: AppBackRow(title: LocaleKeys.gateWaitingTitle.tr()),
            body: GateWaitingBody(
              request: request,
              deliveredLine: LocaleKeys.gateSampleOmarDelivered.tr(),
              totalSeconds: StaffGateWaitingScreen.answerSeconds,
              initialSeconds: StaffGateWaitingScreen.answerSeconds,
              onTimeUp: () => _openAnswer(GateResidentAnswer.noAnswer),
            ),
            pinned: GateWaitingActionsWidget(
              residentName: request.residentName,
              onCallPressed: () {},
              onCancelPressed: () async {
                // Cancelling also takes the request off the list, which
                // must not be read as an answer.
                _isCancelling = true;
                await send(
                  () => serviceLocator<CancelWalkin>()(
                      widget.session.request.requestId),
                  onSuccess: (_) {
                    _hasLeft = true;
                    context.showAppMessage(
                        LocaleKeys.gateBackendRequestCancelled.tr());
                    context.go(GateRoutes.home);
                  },
                );
                if (!_hasLeft) _isCancelling = false;
              },
            ),
          ),
        ),
      ),
    );
  }
}
