import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_notice_row.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_tab_bar_item.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map_marker.dart';
import 'package:kmpndi_staff/core/widgets/app_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_gates_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_guard_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_guards_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_home_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_patrol_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_gates/security_gates_gate_card_widget.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_guard/security_guard_actions_widget.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_guard/security_guard_body.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_guards/security_guards_list_view_widget.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_guards/security_guards_map_view_widget.dart';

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

  testWidgets('v14: security supervisor guards list, map, guard, gates flow',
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

    final gatesShortcut = find.text('البوابات');
    expect(gatesShortcut, findsOneWidget);
    await tester.tap(gatesShortcut);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityGatesScreen), findsOneWidget);
    expect(find.byType(SecurityGatesGateCardWidget), findsNWidgets(3));

    final backButton = find.descendant(
      of: find.byType(AppBackRow),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(backButton.first);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityHomeScreen), findsOneWidget);

    final guardsTabFinder = find.byWidgetPredicate(
        (w) => w is AppFloatingTabBarItem && w.data.icon == AppIcons.shield);
    expect(guardsTabFinder, findsOneWidget);
    await tester.tap(guardsTabFinder);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityGuardsScreen), findsOneWidget);
    expect(find.byType(SecurityGuardsListViewWidget), findsOneWidget);
    expect(find.byType(AppSelectableFilterChipRow), findsOneWidget);
    expect(find.byType(AppListRowCard), findsNWidgets(7));
    expect(find.text('متأخر'), findsOneWidget);

    expect(find.byType(AppSegmentedControl), findsOneWidget);
    await tester.tap(find.text('الخريطة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityGuardsMapViewWidget), findsOneWidget);
    expect(find.byType(AppRouteMap), findsOneWidget);
    expect(find.byType(AppRouteMapMarker), findsNWidgets(5));
    expect(find.byType(AppDarkNoticeRow), findsOneWidget);
    expect(find.text('أيمن فاروق ليس على الخريطة'), findsOneWidget);

    await tester.tap(find.text('القائمة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityGuardsListViewWidget), findsOneWidget);

    final sherifRow = find.text('شريف حمدي');
    expect(sherifRow, findsOneWidget);
    await tester.tap(sherifRow);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityGuardScreen), findsOneWidget);
    expect(find.byType(SecurityGuardBody), findsOneWidget);
    expect(find.byType(SecurityGuardActionsWidget), findsOneWidget);
    expect(find.text('عرض الجولة على الخريطة'), findsOneWidget);
    expect(find.text('اتصل بشريف'), findsOneWidget);

    await tester.tap(find.text('عرض الجولة على الخريطة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SecurityPatrolScreen), findsOneWidget);
  });
}
