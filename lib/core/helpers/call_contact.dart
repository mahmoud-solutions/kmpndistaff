import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../localization/locale_keys.dart';
import '../widgets/app_messages.dart';
import 'phone_call.dart';

Future<void> callContact(BuildContext context, String? phone) async {
  if (phone == null || phone.trim().isEmpty) {
    context.showAppMessage(LocaleKeys.gateBackendNoPhone.tr());
    return;
  }
  if (isMaskedPhone(phone)) {
    context.showAppMessage(LocaleKeys.gateBackendPhoneHidden.tr());
    return;
  }
  final isCalling = await callPhoneNumber(phone);
  if (!isCalling && context.mounted) {
    context.showAppMessage(LocaleKeys.gateBackendCallFailed.tr());
  }
}
