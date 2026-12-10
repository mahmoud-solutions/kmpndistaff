import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_route_point_marker.dart';
import 'package:kmpndi_staff/core/widgets/app_route_point_state.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_blocked_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_cleaning_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_delivery_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_done_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_no_answer_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_task_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_tasks_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_working_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/tech_routes.dart';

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
      'v19: technician finish, blocked, no answer, delivery, cleaning, and long press shortcuts flow',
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

    await tester.longPress(find.text('مهام اليوم'));
    await tester.pumpAndSettle();

    expect(find.byType(TechDeliveryScreen), findsOneWidget);
    expect(find.text('توصيل طرد'), findsOneWidget);
    expect(find.text('بانتظار الاستلام'), findsOneWidget);
    expect(find.text('طرد لعمر حسن'), findsOneWidget);
    expect(find.text('صندوق متوسط الحجم'), findsOneWidget);
    expect(find.text('مكتب الاستقبال'), findsOneWidget);
    expect(find.text('فيلا 27، الباب الرئيسي'), findsOneWidget);
    expect(find.text('6 دقائق سيرًا'), findsOneWidget);
    expect(find.text('عمر حسن'), findsWidgets);

    await tester.tap(find.text('استلمت الطرد'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    await tester.longPress(find.text('انتهت'));
    await tester.pumpAndSettle();

    expect(find.byType(TechCleaningScreen), findsOneWidget);
    expect(find.text('جولة النظافة'), findsOneWidget);
    expect(find.text('حمام السباحة'), findsOneWidget);
    expect(find.text('البنود المتبقية'), findsOneWidget);
    expect(find.text('كراسي الاسترخاء'), findsOneWidget);
    expect(find.text('غرف تبديل الملابس'), findsOneWidget);
    expect(find.text('سلال القمامة'), findsOneWidget);
    expect(find.text('الحمامات'), findsOneWidget);
    expect(find.text('مؤجل'), findsOneWidget);

    final finishCleaningButton = tester.widget<AppPrimaryButton>(
      find.widgetWithText(AppPrimaryButton, 'إنهاء الجولة'),
    );
    expect(finishCleaningButton.onPressed, isNull);

    final initialMarker = tester.widget<AppRoutePointMarker>(
      find.byWidgetPredicate((w) => w is AppRoutePointMarker && w.number == 9),
    );
    expect(initialMarker.state, AppRoutePointState.remaining);

    final donePills = find.widgetWithText(AppSmallPillButton, 'تم');
    expect(donePills, findsNWidgets(3));

    await tester.tap(donePills.first);
    await tester.pumpAndSettle();

    final updatedMarker = tester.widget<AppRoutePointMarker>(
      find.byWidgetPredicate((w) => w is AppRoutePointMarker && w.number == 9),
    );
    expect(updatedMarker.state, AppRoutePointState.done);

    final statusChips = find.widgetWithText(AppStatusChip, 'تم');
    expect(statusChips, findsOneWidget);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    await tester.tap(find.text('فتح المهمة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTaskScreen), findsOneWidget);

    await tester.tap(find.text('أنا في الطريق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('وصلت إلى المكان'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الساكن غير موجود'));
    await tester.pumpAndSettle();

    expect(find.byType(TechNoAnswerScreen), findsOneWidget);
    expect(find.text('الساكن غير موجود'), findsWidgets);
    expect(find.text('مكالمتان دون رد'), findsOneWidget);
    expect(find.text('لم تتمكن من الدخول إلى فيلا 27'), findsOneWidget);
    expect(find.text('ماذا حدث؟'), findsOneWidget);
    expect(find.text('لا أحد في المكان'), findsOneWidget);
    expect(find.text('طلب الساكن التأجيل'), findsOneWidget);
    expect(find.text('الباب مغلق'), findsOneWidget);
    expect(find.text('صورة للباب'), findsOneWidget);

    final reasonCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(reasonCards[0].isSelected, isTrue);
    expect(reasonCards[1].isSelected, isFalse);

    await tester.tap(find.text('طلب الساكن التأجيل'));
    await tester.pumpAndSettle();

    final updatedReasonCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedReasonCards[0].isSelected, isFalse);
    expect(updatedReasonCards[1].isSelected, isTrue);

    await tester.tap(find.text('تسجيل الزيارة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    rootNavigatorKey.currentContext?.go(TechRoutes.working('kitchen-leak'));
    await tester.pumpAndSettle();

    expect(find.byType(TechWorkingScreen), findsOneWidget);

    await tester.tap(find.text('إنهاء المهمة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechDoneScreen), findsOneWidget);
    expect(find.text('إنهاء المهمة'), findsWidgets);
    expect(find.text('تم حل المشكلة'), findsOneWidget);
    expect(find.text('لم تُحل المشكلة'), findsOneWidget);
    expect(find.text('ملاحظة، اختيارية'), findsOneWidget);

    final outcomeCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(outcomeCards[0].isSelected, isTrue);
    expect(outcomeCards[1].isSelected, isFalse);

    await tester.tap(find.text('لم تُحل المشكلة'));
    await tester.pumpAndSettle();

    final updatedOutcomeCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedOutcomeCards[0].isSelected, isFalse);
    expect(updatedOutcomeCards[1].isSelected, isTrue);

    await tester.tap(find.widgetWithText(AppPrimaryButton, 'إنهاء المهمة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechBlockedScreen), findsOneWidget);
    expect(find.text('تعذّر الإكمال'), findsOneWidget);
    expect(find.text('قطعة غير متوفرة'), findsOneWidget);
    expect(find.text('تحتاج إلى تخصص آخر'), findsOneWidget);
    expect(find.text('المكان غير آمن'), findsOneWidget);
    expect(find.text('محبس زاوية للحوض'), findsOneWidget);
    expect(find.text('غير متوفرة في مخزن السباكة'), findsOneWidget);
    expect(find.text('ملاحظة لمخطط الصيانة، اختيارية'), findsOneWidget);

    final blockedCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(blockedCards[0].isSelected, isTrue);

    await tester.tap(find.text('تحتاج إلى تخصص آخر'));
    await tester.pumpAndSettle();

    final updatedBlockedCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedBlockedCards[0].isSelected, isFalse);
    expect(updatedBlockedCards[1].isSelected, isTrue);

    await tester.tap(find.text('إبلاغ مخطط الصيانة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    rootNavigatorKey.currentContext?.go(TechRoutes.done('kitchen-leak'));
    await tester.pumpAndSettle();

    expect(find.byType(TechDoneScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'إنهاء المهمة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);
  });
}
