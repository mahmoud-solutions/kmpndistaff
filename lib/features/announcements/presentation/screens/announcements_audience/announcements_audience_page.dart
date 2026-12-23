import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/entities/announcement_audience_entity.dart';
import '../../../domain/usecases/get_announcement_targets_use_case.dart';
import '../../manger/cubits/announcements_audience_cubit/announcements_audience_cubit.dart';
import 'announcements_audience_screen.dart';

class AnnouncementsAudiencePage extends StatelessWidget {
  const AnnouncementsAudiencePage({super.key, required this.initialAudience});

  final AnnouncementAudienceEntity initialAudience;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnnouncementsAudienceCubit(
        serviceLocator<GetAnnouncementTargetsUseCase>(),
        initialAudience: initialAudience,
      )..getTargets(),
      child: const AnnouncementsAudienceScreen(),
    );
  }
}
