import 'package:url_launcher/url_launcher.dart';

Future<bool> openInGoogleMaps({
  double? latitude,
  double? longitude,
  String? query,
}) async {
  final target = latitude != null && longitude != null
      ? '$latitude,$longitude'
      : (query ?? '').trim();
  if (target.isEmpty) return false;
  final uri = Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': target,
  });
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
