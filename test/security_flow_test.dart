import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/features/auth/presentation/screens/login_screen.dart';
import 'package:kmpndi_staff/features/splash/presentation/screens/splash_screen.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_home_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_incident_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_incidents_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_incident/security_incident_close_sheet_widget.dart';
import 'package:kmpndi_staff/features/shift/presentation/screens/shift_start_screen.dart';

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

  testWidgets(
      'security supervisor flow: picker -> home -> incidents -> incident -> close sheet',
      (tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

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
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(RolePickerScreen), findsOneWidget);

    final securityRoleFinder = find.text('مشرف الأمن');
    expect(securityRoleFinder, findsOneWidget);

    await tester.tap(securityRoleFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ShiftStartScreen), findsOneWidget);

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityHomeScreen), findsOneWidget);

    final openIncidentsTile = find.text('بلاغات مفتوحة');
    expect(openIncidentsTile, findsOneWidget);

    await tester.tap(openIncidentsTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityIncidentsScreen), findsOneWidget);

    final incidentRow = find.text('سيارة متروكة عند البوابة 2');
    expect(incidentRow, findsOneWidget);

    await tester.tap(incidentRow);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityIncidentScreen), findsOneWidget);

    final closeIncidentButton = find.text('إغلاق البلاغ');
    expect(closeIncidentButton, findsOneWidget);

    await tester.tap(closeIncidentButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityIncidentCloseSheetWidget), findsOneWidget);

    final ownerOutcomeChip = find.text('تواصلنا مع المالك');
    expect(ownerOutcomeChip, findsOneWidget);
    await tester.tap(ownerOutcomeChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final sheetCloseButton = find.descendant(
      of: find.byType(SecurityIncidentCloseSheetWidget),
      matching: find.byType(AppPrimaryButton),
    );
    expect(sheetCloseButton, findsOneWidget);

    await tester.tap(sheetCloseButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityIncidentsScreen), findsOneWidget);
  });
}
