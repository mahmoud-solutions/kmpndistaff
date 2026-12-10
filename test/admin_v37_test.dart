import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/features/admin/presentation/admin_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadTestFonts() async {
  final fontFile = File('assets/fonts/Cairo-Regular.ttf');
  if (fontFile.existsSync()) {
    final bytes = fontFile.readAsBytesSync();
    final fontLoader = FontLoader('Cairo')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await fontLoader.load();
  }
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
    initialAppRoute = AdminRoutes.overview;
  });

  testWidgets(
      'v37: admin more, shifts, cover shift, attendance, roles, role permissions flow',
      (tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    rootNavigatorKey = GlobalKey<NavigatorState>();
    initialAppRoute = AdminRoutes.overview;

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

    // 1. Test Overview -> Attendance via decision row
    expect(find.text(LocaleKeys.adminSampleAymanNoShow.tr()), findsOneWidget);
    await tester.tap(find.text(LocaleKeys.adminSampleAymanNoShow.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminMoreAttendance.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminAttendanceLate.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminSampleAymanName.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleMahmoudName.tr()), findsOneWidget);

    final backButton = find.bySemanticsLabel(LocaleKeys.commonBack.tr());
    expect(backButton, findsOneWidget);
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // 2. Test Overview -> Cover shift via decision row
    expect(find.text(LocaleKeys.adminSampleServiceGateUnguarded.tr()),
        findsOneWidget);
    await tester
        .tap(find.text(LocaleKeys.adminSampleServiceGateUnguarded.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminCoverTitle.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminShiftsServiceGate.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleWaleedName.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminCoverSave.tr()), findsOneWidget);

    await tester.tap(find.text(LocaleKeys.adminCoverSave.tr()));
    await tester.pumpAndSettle();

    // 3. Switch to More tab
    final moreTabFinder = find.bySemanticsLabel(LocaleKeys.tabsMore.tr());
    expect(moreTabFinder, findsOneWidget);
    await tester.tap(moreTabFinder);
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.commonMore.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminMoreShifts.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminMoreAttendance.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminMoreRoles.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminMoreAudit.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.commonSignOut.tr()), findsOneWidget);

    // 4. Test More -> Shifts
    await tester.tap(find.text(LocaleKeys.adminMoreShifts.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminMoreShifts.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminShiftsWednesday.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminShiftsMainGate.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminShiftsServiceGate.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminShiftsUnguarded.tr()), findsOneWidget);

    // Tap cover shift pill button
    final coverButton = find.text(LocaleKeys.adminShiftsCover.tr());
    expect(coverButton, findsOneWidget);
    await tester.tap(coverButton);
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminCoverTitle.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleWaleedName.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleSherifName.tr()), findsOneWidget);

    // Select second option
    await tester.tap(find.text(LocaleKeys.adminSampleSherifName.tr()));
    await tester.pumpAndSettle();

    // Save and go back
    await tester.tap(find.text(LocaleKeys.adminCoverSave.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminMoreShifts.tr()), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(LocaleKeys.commonBack.tr()));
    await tester.pumpAndSettle();

    // 5. Test More -> Roles
    await tester.tap(find.text(LocaleKeys.adminMoreRoles.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminMoreRoles.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleGateOfficer.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.rolesSecurityTitle.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.rolesTechTitle.tr()), findsOneWidget);

    // Tap role to open role permissions
    await tester.tap(find.text(LocaleKeys.adminSampleGateOfficer.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminSampleGateOfficer.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminRolesCanDo.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminRolesScan.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminRolesNewVisitor.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminRolesRefuse.tr()), findsOneWidget);
    expect(
        find.text(LocaleKeys.adminRolesSearchResidents.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminRolesSave.tr()), findsOneWidget);

    await tester.tap(find.text(LocaleKeys.adminRolesSave.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminMoreRoles.tr()), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(LocaleKeys.commonBack.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.commonMore.tr()), findsWidgets);
  });
}
