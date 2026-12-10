import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../cubit/phone_sign_in_cubit.dart';
import '../cubit/phone_sign_in_state.dart';
import '../widgets/login/login_body.dart';
import 'staff_sign_in_code_args.dart';

/// `/sign-in`: the staff member types the phone the admin registered.
class StaffSignInPhoneScreen extends StatefulWidget {
  const StaffSignInPhoneScreen({super.key});

  @override
  State<StaffSignInPhoneScreen> createState() => _StaffSignInPhoneScreenState();
}

class _StaffSignInPhoneScreenState extends State<StaffSignInPhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => serviceLocator<PhoneSignInCubit>(),
      child: BlocConsumer<PhoneSignInCubit, PhoneSignInState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        builder: (context, state) => AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.authLoginTitle.tr()),
          body: LoginBody(
            phoneController: _phoneController,
            isSendingCode: state.isSending,
            onSendCodePressed: () => context
                .read<PhoneSignInCubit>()
                .sendSignInCodeToTypedPhone(_phoneController.text),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, PhoneSignInState state) {
    final failure = state.failure;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    final phone = state.phoneTheCodeWasSentTo;
    if (state.status != PhoneSignInStatus.codeSent || phone == null) return;
    context.read<PhoneSignInCubit>().markCodeScreenOpened();
    context.push(
      AppRoutes.signInCodeFor(
        phone: phone,
        resendAfterSeconds: state.resendAfterSeconds,
      ),
      extra: StaffSignInCodeArgs(
        phone: phone,
        resendAfterSeconds: state.resendAfterSeconds,
      ),
    );
  }
}
