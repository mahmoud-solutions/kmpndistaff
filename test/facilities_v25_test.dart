import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_action_card.dart';
import 'package:kmpndi_staff/core/widgets/app_card_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_flashlight_button.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_tab_bar.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_tab_bar_item.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scan_viewfinder.dart';
import 'package:kmpndi_staff/features/facilities/presentation/facilities_routes.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_bookings_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_scan_result_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_scanner_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_today_screen.dart';
import 'package:kmpndi_staff/features/gate/presentation/gate_routes.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/gate_scanner_screen.dart';

Future<void> loadTestFonts() async {
  final fontData = File('assets/fonts/Cairo-Regular.ttf').readAsBytesSync();
  final fontLoader = FontLoader('Cairo');
  fontLoader.addFont(Future.value(ByteData.view(fontData.buffer)));
  await fontLoader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    EasyLocalization.logger.enableLevels = [];
    await loadTestFonts();
  });

  setUp(() {
    rootNavigatorKey = GlobalKey<NavigatorState>();
    initialAppRoute = FacilitiesRoutes.today;
  });

  testWidgets(
    'v25: facilities today, check-in scanner, valid booking, wrong time, bookings, and gate flashlight',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      initialAppRoute = FacilitiesRoutes.today;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: const KmpndiStaffApp(),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(FacilitiesTodayScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppLimeTile, 'حجوزات اليوم'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesBookingsScreen), findsOneWidget);
      await tester.tap(find
          .descendant(
            of: find.byType(AppFloatingTabBar),
            matching: find.byType(AppFloatingTabBarItem),
          )
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesTodayScreen), findsOneWidget);

      await tester.tap(find.descendant(
          of: find.byType(AppActionCard),
          matching: find.byType(AppCardPillButton)));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScanResultScreen), findsOneWidget);
      expect(find.text('حجز صحيح'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'تسجيل الحضور'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesTodayScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'مسح رمز الحجز'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScannerScreen), findsOneWidget);
      expect(find.byType(AppFlashlightButton), findsOneWidget);

      await tester.tap(find.byType(AppFlashlightButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppScanViewfinder));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScanResultScreen), findsOneWidget);
      expect(find.text('حجز صحيح'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'تسجيل الحضور'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesTodayScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'مسح رمز الحجز'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScannerScreen), findsOneWidget);

      await tester.longPress(find.byType(AppScanViewfinder));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScanResultScreen), findsOneWidget);
      expect(find.text('الحجز في موعد آخر'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'مسح رمز آخر'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScannerScreen), findsOneWidget);

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = GateRoutes.scanner;
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: KmpndiStaffApp(key: UniqueKey()),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(GateScannerScreen), findsOneWidget);
      expect(find.byType(AppFlashlightButton), findsOneWidget);
    },
  );
}
