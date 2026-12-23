import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../domain/usecases/post_announcement_use_case.dart';
import '../../manger/cubits/announcements_new_cubit/announcements_new_cubit.dart';
import 'announcements_new_screen.dart';

class AnnouncementsNewPage extends StatelessWidget {
  const AnnouncementsNewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AnnouncementsNewCubit(serviceLocator<PostAnnouncementUseCase>()),
      child: const AnnouncementsNewScreen(),
    );
  }
}
