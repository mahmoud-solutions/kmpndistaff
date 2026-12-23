import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/get_announcements.dart';
import '../../manger/cubits/announcements_read_rate_cubit/announcements_read_rate_cubit.dart';
import 'announcements_read_rate_screen.dart';

class AnnouncementsReadRatePage extends StatelessWidget {
  const AnnouncementsReadRatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnnouncementsReadRateCubit(serviceLocator<GetAnnouncements>())
        ..getPublishedAnnouncements(),
      child: const AnnouncementsReadRateScreen(),
    );
  }
}
