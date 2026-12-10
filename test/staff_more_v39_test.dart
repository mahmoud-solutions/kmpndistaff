import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/shift/presentation/screens/break_screen.dart';
import 'package:kmpndi_staff/features/shift/presentation/screens/shift_end_screen.dart';
import 'package:kmpndi_staff/features/staff_more/presentation/screens/staff_more_screen.dart';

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
    initialAppRoute = '/security/more';
  });

  testWidgets(
      'v39: security supervisor, emergency officer and technician More tab flow',
      (tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    rootNavigatorKey = GlobalKey<NavigatorState>();
    initialAppRoute = '/security/more';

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

    // 1. Security supervisor More tab
    expect(find.byType(StaffMoreScreen), findsOneWidget);
    expect(find.text(LocaleKeys.staffMoreBreak.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.staffMoreEndShift.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.commonSignOut.tr()), findsOneWidget);

    // Break
    await tester.tap(find.text(LocaleKeys.staffMoreBreak.tr()));
    await tester.pumpAndSettle();
    expect(find.byType(BreakScreen), findsOneWidget);
    expect(find.text(LocaleKeys.breakTimeTitle.tr()), findsOneWidget);
    rootNavigatorKey.currentContext!.pop();
    await tester.pumpAndSettle();

    // Shift End
    await tester.tap(find.text(LocaleKeys.staffMoreEndShift.tr()));
    await tester.pumpAndSettle();
    expect(find.byType(ShiftEndScreen), findsOneWidget);
    expect(find.text(LocaleKeys.shiftEndTitle.tr()), findsOneWidget);
    rootNavigatorKey.currentContext!.pop();
    await tester.pumpAndSettle();

    // Sign out confirmation sheet
    await tester.tap(find.text(LocaleKeys.commonSignOut.tr()));
    await tester.pumpAndSettle();
    expect(find.text(LocaleKeys.commonSignOutTitle.tr()), findsOneWidget);
    final confirmButtons = find.text(LocaleKeys.commonSignOut.tr());
    expect(confirmButtons, findsWidgets);
    await tester.tap(confirmButtons.last);
    await tester.pumpAndSettle();
    expect(find.byType(RolePickerScreen), findsOneWidget);

    // 2. Emergency officer More tab
    rootNavigatorKey.currentContext!.go('/emergency/more');
    await tester.pumpAndSettle();
    expect(find.byType(StaffMoreScreen), findsOneWidget);

    // Break for emergency
    await tester.tap(find.text(LocaleKeys.staffMoreBreak.tr()));
    await tester.pumpAndSettle();
    expect(find.byType(BreakScreen), findsOneWidget);
    rootNavigatorKey.currentContext!.pop();
    await tester.pumpAndSettle();

    // Shift End for emergency
    await tester.tap(find.text(LocaleKeys.staffMoreEndShift.tr()));
    await tester.pumpAndSettle();
    expect(find.byType(ShiftEndScreen), findsOneWidget);
    rootNavigatorKey.currentContext!.pop();
    await tester.pumpAndSettle();

    // 3. Technician More tab
    rootNavigatorKey.currentContext!.go('/tech/more');
    await tester.pumpAndSettle();
    expect(find.byType(StaffMoreScreen), findsOneWidget);

    // Break for tech
    await tester.tap(find.text(LocaleKeys.staffMoreBreak.tr()));
    await tester.pumpAndSettle();
    expect(find.byType(BreakScreen), findsOneWidget);
    rootNavigatorKey.currentContext!.pop();
    await tester.pumpAndSettle();

    // Shift End for tech
    await tester.tap(find.text(LocaleKeys.staffMoreEndShift.tr()));
    await tester.pumpAndSettle();
    expect(find.byType(ShiftEndScreen), findsOneWidget);
    rootNavigatorKey.currentContext!.pop();
    await tester.pumpAndSettle();
  });
}
