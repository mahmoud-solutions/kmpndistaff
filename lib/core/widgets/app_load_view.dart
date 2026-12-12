import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../errors/failure_message.dart';
import '../localization/locale_keys.dart';
import '../presentation/load_cubit.dart';
import '../presentation/load_state.dart';
import '../result/result.dart';
import '../theme/app_icons.dart';
import 'app_pinned_actions.dart';
import 'app_primary_button.dart';
import 'app_scaffold.dart';
import 'app_skeleton_body.dart';
import 'app_status_body.dart';
import 'app_surface_scope.dart';

/// Reads a screen's data from the backend, then builds the screen with it.
/// While reading it shows a skeleton of the screen, and on failure the reason with
/// «إعادة المحاولة», inside the same scaffold frame ([backRow], [surface]).
///
/// [builder] gets the data and `reload` (to call after an action).
class AppLoadView<T> extends StatelessWidget {
  const AppLoadView({
    super.key,
    required this.load,
    required this.builder,
    this.backRow,
    this.surface = AppSurface.light,
    this.hasTabBar = false,
    this.refreshEvery,
  });

  final ResultFuture<T> Function() load;
  final Widget Function(
    BuildContext context,
    T data,
    Future<void> Function() reload,
  ) builder;
  final Widget? backRow;
  final AppSurface surface;
  final bool hasTabBar;
  final Duration? refreshEvery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoadCubit<T>>(
      create: (_) => LoadCubit<T>(load, refreshEvery: refreshEvery)..load(),
      child: BlocBuilder<LoadCubit<T>, LoadState<T>>(
        builder: (context, state) {
          final cubit = context.read<LoadCubit<T>>();
          if (state.hasValue && state.status != LoadStatus.failure) {
            return builder(
              context,
              state.data as T,
              () => cubit.load(isSilent: true),
            );
          }
          final failure = state.failure;
          return AppScaffold(
            backRow: backRow,
            surface: surface,
            hasTabBar: hasTabBar,
            body: failure == null
                ? AppSkeletonBody(showsHeader: backRow == null)
                : AppStatusBody.message(
                    icon: AppIcons.wifiOff,
                    title: LocaleKeys.commonLoadFailed.tr(),
                    line: failure.toLocalizedMessage(),
                  ),
            pinned: failure == null
                ? null
                : AppPinnedActions(
                    primary: AppPrimaryButton(
                      label: LocaleKeys.commonRetry.tr(),
                      icon: AppIcons.rotateCw,
                      onPressed: cubit.load,
                    ),
                  ),
          );
        },
      ),
    );
  }
}
