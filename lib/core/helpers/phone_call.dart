import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's own dialer with [phone]. Returns false when there is no
/// usable number (empty or masked, as `••••3437`) or the dialer did not open.
Future<bool> callPhoneNumber(String? phone) async {
  final digits = phone?.replaceAll(RegExp(r'[^0-9+]'), '') ?? '';
  if (digits.length < 3 || (phone?.contains('•') ?? false)) return false;
  final dialed = digits.length >= 11 &&
          !digits.startsWith('+') &&
          !digits.startsWith('0')
      ? '+$digits'
      : digits;
  try {
    return await launchUrl(Uri(scheme: 'tel', path: dialed));
  } on Exception {
    return false;
  }
}

/// A number the server masked for this officer (`residents.records.view`
/// unmasks it).
bool isMaskedPhone(String? phone) => phone?.contains('•') ?? false;
