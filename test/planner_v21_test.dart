import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/features/planner/presentation/planner_routes.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_due_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_home_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_more_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_new_task_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_recurring_screen.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_technicians_screen.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';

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
      'v21: planner new task, due times, technicians, recurring maintenance, and more flow',
      (tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    initialAppRoute = PlannerRoutes.home;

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

    expect(find.byType(PlannerHomeScreen), findsOneWidget);

    final newTaskButton = find.text('مهمة جديدة');
    expect(newTaskButton, findsOneWidget);
    await tester.tap(newTaskButton);
    await tester.pumpAndSettle();

    expect(find.byType(PlannerNewTaskScreen), findsOneWidget);
    expect(find.text('التخصص'), findsOneWidget);
    expect(find.text('سباكة'), findsOneWidget);
    expect(find.text('كهرباء'), findsOneWidget);
    expect(find.text('تكييف'), findsOneWidget);
    expect(find.text('نظافة'), findsOneWidget);
    expect(find.text('مبنى 3، الدور 4'), findsOneWidget);
    expect(find.text('وصف المشكلة'), findsOneWidget);
    expect(find.text('عاجلة'), findsOneWidget);

    final tradeChips =
        tester.widgetList<AppFilterChip>(find.byType(AppFilterChip)).toList();
    expect(tradeChips[0].isSelected, isFalse);
    expect(tradeChips[1].isSelected, isTrue);

    await tester.tap(find.text('سباكة'));
    await tester.pumpAndSettle();

    final updatedTradeChips =
        tester.widgetList<AppFilterChip>(find.byType(AppFilterChip)).toList();
    expect(updatedTradeChips[0].isSelected, isTrue);
    expect(updatedTradeChips[1].isSelected, isFalse);

    await tester.tap(find.text('إنشاء المهمة'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerHomeScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('الفنيون'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerTechniciansScreen), findsOneWidget);
    expect(find.text('فنيو الوردية الآن'), findsOneWidget);
    expect(find.text('تامر صالح'), findsOneWidget);
    expect(find.text('أحمد ربيع'), findsOneWidget);
    expect(find.text('حسن جمال'), findsOneWidget);
    expect(find.text('محمد سامي'), findsOneWidget);
    expect(find.text('كريم سعيد'), findsOneWidget);
    expect(find.text('متاح'), findsWidgets);
    expect(find.text('استراحة'), findsOneWidget);
    expect(find.text('خارج الكمبوند'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('المزيد'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerMoreScreen), findsOneWidget);
    expect(find.text('المواعيد'), findsOneWidget);
    expect(find.text('الصيانة الدورية'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    await tester.tap(find.text('المواعيد'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerDueScreen), findsOneWidget);
    expect(find.text('قاربت على التأخر'), findsOneWidget);
    expect(find.text('متأخرة'), findsOneWidget);
    expect(find.text('في موعدها'), findsOneWidget);
    expect(find.text('التكييف لا يبرد'), findsOneWidget);
    expect(find.text('انقطاع كهرباء المطبخ'), findsOneWidget);
    expect(find.text('انسداد مصرف الحمام'), findsOneWidget);
    expect(find.text('بقيت ساعة'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerMoreScreen), findsOneWidget);

    await tester.tap(find.text('الصيانة الدورية'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerRecurringScreen), findsOneWidget);
    expect(find.text('فحص مضخات حمام السباحة'), findsOneWidget);
    expect(find.text('تنظيف فلاتر تكييف النادي'), findsOneWidget);
    expect(find.text('فحص مولد الكهرباء'), findsOneWidget);
    expect(find.text('تنظيف خزانات المياه'), findsOneWidget);
    expect(find.text('إضافة صيانة دورية'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerMoreScreen), findsOneWidget);

    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الخروج؟'), findsOneWidget);

    final confirmSignOutButton = find.descendant(
      of: find.byType(AppPrimaryButton),
      matching: find.text('تسجيل الخروج'),
    );
    await tester.tap(confirmSignOutButton);
    await tester.pumpAndSettle();

    expect(find.byType(RolePickerScreen), findsOneWidget);
  });
}
