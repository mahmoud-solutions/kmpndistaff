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
    initialAppRoute = AdminRoutes.more;
  });

  testWidgets(
      'v38: admin audit log, settings, subscription, cancellation policy flow',
      (tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    rootNavigatorKey = GlobalKey<NavigatorState>();
    initialAppRoute = AdminRoutes.more;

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

    // 1. More -> Audit log
    expect(find.text(LocaleKeys.adminMoreAudit.tr()), findsOneWidget);
    await tester.tap(find.text(LocaleKeys.adminMoreAudit.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminAuditGates.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminAuditMaintenance.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminAuditResidents.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminAuditFinance.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminAuditDownload.tr()), findsOneWidget);

    // Tap back to return to More
    final backButton = find.bySemanticsLabel(LocaleKeys.commonBack.tr());
    expect(backButton, findsOneWidget);
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // 2. Switch to Settings tab
    final settingsTabFinder =
        find.bySemanticsLabel(LocaleKeys.tabsSettings.tr());
    expect(settingsTabFinder, findsOneWidget);
    await tester.tap(settingsTabFinder);
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminSettingsTitle.tr()), findsWidgets);
    expect(find.text(LocaleKeys.adminSettingsPolicy.tr()), findsOneWidget);
    expect(
        find.text(LocaleKeys.adminSettingsSubscription.tr()), findsOneWidget);

    // 3. Settings -> Cancellation Policy
    await tester.tap(find.text(LocaleKeys.adminSettingsPolicy.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminPolicyFullRefund.tr()), findsOneWidget);
    expect(
        find.text(LocaleKeys.adminPolicyAllowException.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminPolicyImpact.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminPolicySave.tr()), findsOneWidget);

    // Save policy and pop back to Settings
    await tester.tap(find.text(LocaleKeys.adminPolicySave.tr()));
    await tester.pumpAndSettle();

    // 4. Settings -> Subscription
    expect(
        find.text(LocaleKeys.adminSettingsSubscription.tr()), findsOneWidget);
    await tester.tap(find.text(LocaleKeys.adminSettingsSubscription.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminSubscriptionActive.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSubscriptionPlan.tr()), findsOneWidget);
    expect(
        find.text(LocaleKeys.adminSubscriptionBusiness.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.adminSubscriptionRenewal.tr()), findsOneWidget);
    expect(
        find.text(LocaleKeys.adminSubscriptionNearLimit.tr()), findsOneWidget);
    expect(
        find.text(LocaleKeys.adminSubscriptionIncrease.tr()), findsOneWidget);

    // Tap back to return to Settings
    await tester.tap(find.bySemanticsLabel(LocaleKeys.commonBack.tr()));
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.adminSettingsTitle.tr()), findsWidgets);
  });
}
