import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_reply_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../domain/entities/residents_chat_message_entity.dart';
import '../widgets/residents_complaint/residents_complaint_body.dart';

class ResidentsComplaintScreen extends StatelessWidget {
  const ResidentsComplaintScreen({super.key, required this.complaintId});

  final String complaintId;

  List<ResidentsChatMessageEntity> get _messages => [
        ResidentsChatMessageEntity(
          text: LocaleKeys.residentsSampleMessage1.tr(),
          time: LocaleKeys.residentsSampleTuesdayAt
              .tr(namedArgs: {'time': formatClock('01:10')}),
          isFromStaff: false,
        ),
        ResidentsChatMessageEntity(
          text: LocaleKeys.residentsSampleMessage2.tr(),
          time: LocaleKeys.residentsSampleTuesdayAt
              .tr(namedArgs: {'time': formatClock('09:30')}),
          isFromStaff: true,
        ),
        ResidentsChatMessageEntity(
          text: LocaleKeys.residentsSampleMessage3.tr(),
          time: LocaleKeys.residentsSampleYesterdayAt
              .tr(namedArgs: {'time': formatClock('00:45')}),
          isFromStaff: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsComplaintTitle.tr()),
      body: ResidentsComplaintBody(
        statusIcon: AppIcons.volume2,
        statusLabel: LocaleKeys.residentsComplaintsOpen.tr(),
        title: LocaleKeys.residentsSampleNoiseTitle.tr(),
        from: LocaleKeys.residentsComplaintsFrom.tr(
            namedArgs: {'name': LocaleKeys.residentsSampleLostCardLine.tr()}),
        messages: _messages,
      ),
      pinned: AppPinnedActions(
        secondary: Center(
          child: AppTextLink(
              label: LocaleKeys.residentsComplaintCloseWithMessage.tr(),
              onPressed: () => context.pop()),
        ),
        primary: AppReplyBar(
          hint: LocaleKeys.residentsComplaintReplyHint.tr(),
          sendLabel: LocaleKeys.residentsComplaintSend.tr(),
        ),
      ),
    );
  }
}
