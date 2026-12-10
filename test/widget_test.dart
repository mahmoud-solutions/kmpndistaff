import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/features/auth/presentation/screens/login_screen.dart';
import 'package:kmpndi_staff/features/splash/presentation/screens/splash_screen.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/gate_home_screen.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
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

  test('every role ends with more tab and has 3 to 5 tabs', () {
    for (final role in StaffRole.values) {
      expect(role.tabs.last.segment, 'more');
      expect(role.tabs.last.labelKey, LocaleKeys.tabsMore);
      expect(role.tabs.length, inInclusiveRange(3, 5));
    }
  });

  test('thousands formatting formats correctly', () {
    expect(formatThousands(4800), '4,800');
    expect(formatThousands(0), '0');
    expect(formatThousands(1000000), '1,000,000');
  });

  test('countdown formats to mm:ss with isolate', () {
    expect(
        formatCountdown(78),
        r'\u20661:18\u2069'
            .replaceAll(r'\u2066', '\u2066')
            .replaceAll(r'\u2069', '\u2069'));
    expect(
        formatCountdown(0),
        r'\u20660:00\u2069'
            .replaceAll(r'\u2066', '\u2066')
            .replaceAll(r'\u2069', '\u2069'));
  });

  test('phone validation validates Egyptian numbers', () {
    expect(validateEgyptianMobile('01012345678'), isNull);
    expect(validateEgyptianMobile('01112345678'), isNull);
    expect(validateEgyptianMobile('01212345678'), isNull);
    expect(validateEgyptianMobile('01512345678'), isNull);
    expect(validateEgyptianMobile('01312345678'), isNotNull);
    expect(validateEgyptianMobile(''), isNotNull);
  });

  test('national ID validation validates 14 digits starting with 2 or 3', () {
    expect(validateNationalId('29901011234567'), isNull);
    expect(validateNationalId('30101011234567'), isNull);
    expect(validateNationalId('19901011234567'), isNotNull);
    expect(validateNationalId('123'), isNotNull);
  });

  testWidgets(
      'app boots into splash then role picker and navigates to sign in and home',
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

    final gateRoleFinder = find.text('ضابط البوابة');
    expect(gateRoleFinder, findsOneWidget);

    await tester.tap(gateRoleFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(LoginScreen), findsOneWidget);

    final faceIdFinder = find.text('الدخول ببصمة الوجه');
    expect(faceIdFinder, findsOneWidget);

    await tester.tap(faceIdFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ShiftStartScreen), findsOneWidget);

    final startShiftFinder = find.text('ابدأ الوردية');
    expect(startShiftFinder, findsOneWidget);

    await tester.tap(startShiftFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(GateHomeScreen), findsOneWidget);
  });
}
