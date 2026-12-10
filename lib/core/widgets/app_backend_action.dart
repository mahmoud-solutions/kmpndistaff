import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../presentation/action_cubit.dart';
import '../result/result.dart';
import 'app_messages.dart';

/// Gives [builder] whether an action is being sent and a way to send one.
/// A failure is shown as a message; [onSuccess] runs only when it worked.
class AppBackendAction extends StatelessWidget {
  const AppBackendAction({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    bool isBusy,
    Future<void> Function<T>(
      ResultFuture<T> Function() action, {
      void Function(T value)? onSuccess,
    }) send,
  ) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActionCubit(),
      child: BlocBuilder<ActionCubit, bool>(
        builder: (context, isBusy) {
          final cubit = context.read<ActionCubit>();
          Future<void> send<T>(
            ResultFuture<T> Function() action, {
            void Function(T value)? onSuccess,
          }) async {
            final result = await cubit.run(action);
            if (result == null || !context.mounted) return;
            result.match(
              context.showFailureMessage,
              (value) => onSuccess?.call(value),
            );
          }

          return builder(context, isBusy, send);
        },
      ),
    );
  }
}
