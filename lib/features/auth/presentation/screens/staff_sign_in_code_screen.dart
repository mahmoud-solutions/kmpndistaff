import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../cubit/otp_verification_cubit.dart';
import '../cubit/otp_verification_state.dart';
import '../navigation/staff_entry_navigation.dart';
import '../widgets/otp/otp_body.dart';
import 'staff_sign_in_code_args.dart';

/// `/sign-in/code`: the 6-digit code sent by SMS.
class StaffSignInCodeScreen extends StatefulWidget {
  const StaffSignInCodeScreen({super.key, required this.args});

  final StaffSignInCodeArgs args;

  @override
  State<StaffSignInCodeScreen> createState() => _StaffSignInCodeScreenState();
}

class _StaffSignInCodeScreenState extends State<StaffSignInCodeScreen> {
  /// The last complete code typed, for the "Confirm" button.
  String _enteredCode = '';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => serviceLocator<OtpVerificationCubit>()
        ..startVerificationForPhone(
          phone: widget.args.phone,
          resendAfterSeconds: widget.args.resendAfterSeconds,
        ),
      child: BlocConsumer<OtpVerificationCubit, OtpVerificationState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        builder: (context, state) {
          final cubit = context.read<OtpVerificationCubit>();
          return AppScaffold(
            backRow: AppBackRow(title: LocaleKeys.authOtpTitle.tr()),
            body: OtpBody(
              key: ValueKey(state.codeSendCount),
              phone: widget.args.phone,
              resendSeconds: state.resendAfterSeconds,
              codeLength: OtpVerificationCubit.codeLength,
              isConfirming: state.status == OtpVerificationStatus.verifying,
              wrongCodeCount: state.wrongCodeCount, //
              onEditNumberPressed: () => context.pop(),
              onCodeCompleted: (code) {
                _enteredCode = code;
                cubit.verifyEnteredCode(code);
              },
              onConfirmPressed: () => cubit.verifyEnteredCode(_enteredCode),
              onResendPressed: cubit.resendSignInCode,
            ),
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, OtpVerificationState state) {
    if (state.status == OtpVerificationStatus.verified) {
      StaffEntryNavigation.continueAfterSignIn(context);
      return;
    }
    final failure = state.failure;
    if (failure == null) return;
    final attemptsLeft =
        failure is ValidationFailure ? failure.attemptsLeft : null;
    if (attemptsLeft != null) {
      context.showAppMessage(LocaleKeys.authAttemptsLeft
          .tr(namedArgs: {'count': '$attemptsLeft'}));
    } else {
      context.showFailureMessage(failure);
    }
  }
}
