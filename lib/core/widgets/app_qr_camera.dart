import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// A live camera preview that reads QR codes.
///
/// The screen owns [controller], so it can turn the torch on and pause the
/// camera while a scan is being checked. Each code is reported as text.
class AppQrCamera extends StatelessWidget {
  const AppQrCamera(
      {super.key, required this.controller, required this.onCode});

  final MobileScannerController controller;
  final ValueChanged<String> onCode;

  /// A controller set up for QR codes that reports the same code only once.
  static MobileScannerController newController() => MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: controller,
      onDetect: (capture) {
        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue?.trim();
          if (value != null && value.isNotEmpty) {
            onCode(value);
            return;
          }
        }
      },
    );
  }
}
