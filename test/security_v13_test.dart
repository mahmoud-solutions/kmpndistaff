import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_notice_row.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_tab_bar_item.dart';
import 'package:kmpndi_staff/core/widgets/app_ink_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map.dart';
import 'package:kmpndi_staff/core/widgets/app_round_icon_button.dart';
import 'package:kmpndi_staff/core/widgets/app_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_switch.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_home_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_incidents_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_new_incident_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_patrol_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_patrols_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_patrol/security_patrol_point_row_widget.dart';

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

  testWidgets('v13: security supervisor new incident and patrols flow',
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

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(RolePickerScreen), findsOneWidget);
    await tester.tap(find.text('مشرف الأمن'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityHomeScreen), findsOneWidget);

    await tester.tap(find.text('بلاغات مفتوحة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityIncidentsScreen), findsOneWidget);

    final plusButton = find.byType(AppRoundIconButton);
    expect(plusButton, findsOneWidget);
    await tester.tap(plusButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityNewIncidentScreen), findsOneWidget);
    expect(find.byType(AppDarkNoticeRow), findsOneWidget);
    expect(find.byType(AppTextField), findsOneWidget);
    expect(find.text('البوابة 2'), findsOneWidget);

    final switchFinder = find.byType(AppSwitch);
    expect(switchFinder, findsOneWidget);
    await tester.tap(switchFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final sendButton = find.text('إرسال البلاغ');
    expect(sendButton, findsOneWidget);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityIncidentsScreen), findsOneWidget);

    final patrolTabFinder = find.byWidgetPredicate(
        (w) => w is AppFloatingTabBarItem && w.data.icon == AppIcons.route);
    expect(patrolTabFinder, findsOneWidget);
    await tester.tap(patrolTabFinder);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityPatrolsScreen), findsOneWidget);
    expect(find.text('كيف تعمل الجولة؟'), findsOneWidget);
    expect(find.text('الجولة الليلية'), findsOneWidget);
    expect(find.byType(AppInkChip), findsOneWidget);

    await tester.tap(find.text('الجولة الليلية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityPatrolScreen), findsOneWidget);
    expect(find.byType(AppSegmentedControl), findsOneWidget);
    expect(find.byType(SecurityPatrolPointRowWidget), findsNWidgets(9));
    expect(find.text('التالية'), findsOneWidget);
    expect(find.byType(AppRouteMap), findsNothing);

    await tester.tap(find.text('الخريطة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AppRouteMap), findsOneWidget);
    expect(find.text('اتصل بشريف حمدي'), findsOneWidget);
  });
}
