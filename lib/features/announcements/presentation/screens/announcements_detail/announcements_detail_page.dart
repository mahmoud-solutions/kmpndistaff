import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/get_announcement_detail_use_case.dart';
import '../../../domain/usecases/put_announcement_published_use_case.dart';
import '../../manger/cubits/announcements_detail_cubit/announcements_detail_cubit.dart';
import 'announcements_detail_screen.dart';

class AnnouncementsDetailPage extends StatelessWidget {
  const AnnouncementsDetailPage({super.key, required this.announcementId});

  final int announcementId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnnouncementsDetailCubit(
        serviceLocator<GetAnnouncementDetailUseCase>(),
        serviceLocator<PutAnnouncementPublishedUseCase>(),
        announcementId: announcementId,
      )..getDetail(),
      child: const AnnouncementsDetailScreen(),
    );
  }
}
