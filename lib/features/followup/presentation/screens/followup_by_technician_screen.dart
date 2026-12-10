import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/followup_technician_score_entity.dart';
import '../widgets/followup_by_technician/followup_by_technician_body.dart';

class FollowupByTechnicianScreen extends StatelessWidget {
  const FollowupByTechnicianScreen({super.key});

  List<String> get _periods => [
        LocaleKeys.followupByTechnicianThisMonth.tr(),
        LocaleKeys.followupByTechnicianLast3Months.tr(),
      ];

  List<FollowupTechnicianScoreEntity> get _technicians => [
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleKarimLetter.tr(),
          name: LocaleKeys.followupSampleKarimName.tr(),
          line: LocaleKeys.followupSampleKarimLine.tr(),
          average: '3.9',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleTamerLetter.tr(),
          name: LocaleKeys.followupSampleTamerName.tr(),
          line: LocaleKeys.followupSampleTamerLine.tr(),
          average: '4.1',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleAhmedLetter.tr(),
          name: LocaleKeys.followupSampleAhmedName.tr(),
          line: LocaleKeys.followupSampleAhmedLine.tr(),
          average: '4.4',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleMohamedLetter.tr(),
          name: LocaleKeys.followupSampleMohamedName.tr(),
          line: LocaleKeys.followupSampleMohamedLine.tr(),
          average: '4.7',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleHassanLetter.tr(),
          name: LocaleKeys.followupSampleHassanName.tr(),
          line: LocaleKeys.followupSampleHassanLine.tr(),
          average: '4.8',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.followupByTechnicianTitle.tr()),
      body: FollowupByTechnicianBody(
          periods: _periods, technicians: _technicians),
    );
  }
}
