import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum CurrentLocationOutcome { found, serviceOff, denied, deniedForever, failed }

abstract final class LocationService {
  static Future<(CurrentLocationOutcome, Position?)> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (CurrentLocationOutcome.serviceOff, null);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return (CurrentLocationOutcome.deniedForever, null);
      }
      if (permission == LocationPermission.denied) {
        return (CurrentLocationOutcome.denied, null);
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (CurrentLocationOutcome.found, position);
    } catch (_) {
      return (CurrentLocationOutcome.failed, null);
    }
  }

  static Future<void> openSettings() => Geolocator.openAppSettings();

  static Future<void> openLocationSettings() =>
      Geolocator.openLocationSettings();

  static Future<(double, double)?> search(String query) async {
    final text = query.trim();
    if (text.isEmpty) return null;
    try {
      final results = await locationFromAddress(text);
      if (results.isEmpty) return null;
      return (results.first.latitude, results.first.longitude);
    } catch (_) {
      return null;
    }
  }

  static Future<String?> addressOf(double latitude, double longitude) async {
    try {
      await setLocaleIdentifier('ar_EG');
      final places = await placemarkFromCoordinates(latitude, longitude);
      if (places.isEmpty) return null;
      final place = places.first;
      final parts = <String>[];
      for (final part in [
        place.street,
        place.name,
        place.subLocality,
        place.locality,
      ]) {
        final value = part?.trim() ?? '';
        if (value.isEmpty || parts.contains(value)) continue;
        if (parts.any((existing) => existing.contains(value))) continue;
        parts.add(value);
        if (parts.length == 2) break;
      }
      return parts.isEmpty ? null : parts.join('، ');
    } catch (_) {
      return null;
    }
  }
}
