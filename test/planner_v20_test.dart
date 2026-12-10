import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_decision_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_home_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_task_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_tasks_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_incident_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/security_routes.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_incident/security_incident_close_sheet_widget.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_fault_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_tasks_screen.dart';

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
    initialAppRoute = AppRoutes.splash;
  });

  testWidgets(
      'v20: technician report fault, planner home/decision/tasks/task, and security close incident flow',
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

    await tester.tap(find.text('فني الصيانة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    final faultShortcut = find.text('الإبلاغ عن عطل');
    await tester.ensureVisible(faultShortcut);
    await tester.tap(faultShortcut);
    await tester.pumpAndSettle();

    expect(find.byType(TechFaultScreen), findsOneWidget);
    expect(find.text('نوع العطل'), findsOneWidget);
    expect(find.text('مواسير'), findsOneWidget);
    expect(find.text('كهرباء'), findsOneWidget);
    expect(find.text('تلف عام'), findsOneWidget);
    expect(find.text('مبنى 5، المدخل'), findsOneWidget);
    expect(find.text('ماذا رأيت؟'), findsOneWidget);
    expect(find.text('عاجل'), findsOneWidget);
    expect(find.text('إضافة صورة'), findsOneWidget);

    await tester.tap(find.text('كهرباء'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إرسال البلاغ'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    rootNavigatorKey.currentContext?.go(AppRoutes.rolePicker);
    await tester.pumpAndSettle();

    await tester.tap(find.text('مخطط الصيانة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerHomeScreen), findsOneWidget);
    expect(find.text('صباح الخير، رشا'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('قيد التنفيذ'), findsWidgets);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('بانتظار قطعة'), findsWidgets);
    expect(find.text('يحتاج إلى قرارك'), findsOneWidget);
    expect(find.text('إنارة الممر في مبنى 3'), findsOneWidget);
    expect(find.text('اتخاذ قرار'), findsOneWidget);
    expect(find.text('مهمة جديدة'), findsOneWidget);

    await tester.tap(find.text('اتخاذ قرار'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerDecisionScreen), findsOneWidget);
    expect(find.text('قرار المهمة'), findsOneWidget);
    expect(find.text('لم تُحل المشكلة'), findsOneWidget);
    expect(find.text('إنارة الممر في مبنى 3'), findsOneWidget);
    expect(find.text('قرارك'), findsOneWidget);
    expect(find.text('التعاقد مع جهة خارجية'), findsOneWidget);
    expect(find.text('إرسالها إلى فني آخر'), findsOneWidget);
    expect(find.text('إغلاق المهمة'), findsOneWidget);

    final decisionCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(decisionCards[0].isSelected, isTrue);
    expect(decisionCards[1].isSelected, isFalse);

    await tester.tap(find.text('إرسالها إلى فني آخر'));
    await tester.pumpAndSettle();

    final updatedDecisionCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedDecisionCards[0].isSelected, isFalse);
    expect(updatedDecisionCards[1].isSelected, isTrue);

    await tester.tap(find.text('تنفيذ القرار'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerHomeScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('المهام'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerTasksScreen), findsOneWidget);
    expect(
        find.text('يُوزَّع العمل تلقائيًا على فنيي الوردية'), findsOneWidget);
    expect(find.text('لا يوجد فني'), findsOneWidget);
    expect(find.text('تسريب حوض المطبخ'), findsOneWidget);
    expect(find.text('انقطاع الكهرباء في المطبخ'), findsOneWidget);
    expect(find.text('التكييف لا يبرد'), findsOneWidget);
    expect(find.text('انسداد مصرف الحمام'), findsOneWidget);

    await tester.tap(find.text('تسريب حوض المطبخ'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerTaskScreen), findsOneWidget);
    expect(find.text('المهمة'), findsWidgets);
    expect(
      find.text(LocaleKeys.plannerTaskWorkingSince
          .tr(namedArgs: {'time': formatClock('10:04')})),
      findsOneWidget,
    );
    expect(find.text('تسريب حوض المطبخ'), findsOneWidget);
    expect(find.text('المكان'), findsOneWidget);
    expect(find.text('فيلا 27، المطبخ'), findsOneWidget);
    expect(find.text('التخصص'), findsOneWidget);
    expect(find.text('سباكة'), findsOneWidget);
    expect(find.text('أُنشئت'), findsOneWidget);
    expect(find.text('تامر صالح'), findsOneWidget);
    expect(find.text('فني سباكة'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
    expect(find.text('إضافة ملاحظة داخلية'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerTasksScreen), findsOneWidget);

    rootNavigatorKey.currentContext
        ?.go(SecurityRoutes.incident('abandoned-car'));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityIncidentScreen), findsOneWidget);

    await tester.tap(find.text('إغلاق البلاغ'));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityIncidentCloseSheetWidget), findsOneWidget);
    expect(find.text('سُحبت السيارة'), findsOneWidget);
    expect(find.text('تواصلنا مع المالك'), findsOneWidget);
    expect(find.text('بلاغ غير صحيح'), findsOneWidget);

    final chips =
        tester.widgetList<AppFilterChip>(find.byType(AppFilterChip)).toList();
    expect(chips[0].isSelected, isTrue);
    expect(chips[1].isSelected, isFalse);

    await tester.tap(find.text('تواصلنا مع المالك'));
    await tester.pumpAndSettle();

    final updatedChips =
        tester.widgetList<AppFilterChip>(find.byType(AppFilterChip)).toList();
    expect(updatedChips[0].isSelected, isFalse);
    expect(updatedChips[1].isSelected, isTrue);
  });
}
