import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import 'widgets/announcements_read_rate_view_body.dart';

class AnnouncementsReadRateScreen extends StatelessWidget {
  const AnnouncementsReadRateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.announcementsReadRateTitle.tr()),
      body: const AnnouncementsReadRateViewBody(),
    );
  }
}
