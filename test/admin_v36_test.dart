import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/features/admin/presentation/admin_routes.dart';
import 'package:kmpndi_staff/features/finance/presentation/finance_routes.dart';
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
      'v36: admin overview, staff, profile (+ stop sheet), add staff 2 steps, finance More 3 rows',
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

    expect(
        find.text(LocaleKeys.adminOverviewNeedsDecision.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleAymanNoShow.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSampleServiceGateUnguarded.tr()),
        findsOneWidget);

    final staffTabFinder = find.bySemanticsLabel(LocaleKeys.tabsStaff.tr());
    expect(staffTabFinder, findsOneWidget);
    await tester.tap(staffTabFinder);
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminStaffTitle.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminSampleMahmoudName.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminStaffAdd.tr()), findsOneWidget);

    await tester.tap(find.text(LocaleKeys.adminSampleMahmoudName.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminProfileTitle.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminProfileStop.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminProfileEditRole.tr()), findsOneWidget);

    await tester.tap(find.text(LocaleKeys.adminProfileStop.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.commonBack.tr()), findsOneWidget);
    final stopButtons = find.text(LocaleKeys.adminProfileStop.tr());
    expect(stopButtons, findsWidgets);

    await tester.tap(stopButtons.last);
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminStaffTitle.tr()), findsWidgets);

    await tester.tap(find.text(LocaleKeys.adminStaffAdd.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminAddStaffHint.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminAddStaffNext.tr()), findsOneWidget);

    await tester.tap(find.text(LocaleKeys.adminAddStaffNext.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminAddStaffRoleTitle.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminAddStaffSendInvite.tr()), findsOneWidget);

    await tester.tap(find.text(LocaleKeys.adminAddStaffSendInvite.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminStaffTitle.tr()), findsWidgets);

    rootNavigatorKey.currentContext!.go(FinanceRoutes.more);
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.financeMoreDisputes.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.financeMoreOverdue.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.financeMoreReports.tr()), findsOneWidget);
    expect(find.text('تسوية الخزينة'), findsNothing);
  });
}
