import 'package:flutter/widgets.dart';

import '../../../../core/helpers/call_contact.dart';

Future<void> callSecurityContact(BuildContext context, String? phone) =>
    callContact(context, phone);
