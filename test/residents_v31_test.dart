import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_chat_bubble.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_reply_bar.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/residents_routes.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_block_card_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_cards_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_complaint_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_complaints_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_inbox_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_issue_card_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_more_screen.dart';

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
    initialAppRoute = ResidentsRoutes.complaints;
  });

  testWidgets(
    'v31: resident services — complaints, complaint, reply bar, more, cards, block card, issue card flow',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.complaints;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: KmpndiStaffApp(key: UniqueKey()),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsComplaintsScreen), findsOneWidget);
      expect(find.text('الشكاوى'), findsWidgets);
      expect(find.text('لا يُكشف اسم صاحب الشكوى للطرف الآخر'), findsOneWidget);
      expect(find.text('مفتوحة'), findsWidgets);
      expect(find.text('مغلقة'), findsOneWidget);

      final firstComplaint = find.text('إزعاج متأخر في المبنى 5');
      expect(firstComplaint, findsOneWidget);
      await tester.tap(firstComplaint);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsComplaintScreen), findsOneWidget);
      expect(find.byType(AppChatBubble), findsNWidgets(3));
      expect(find.text('إغلاق الشكوى برسالة للساكنة'), findsOneWidget);
      expect(find.byType(AppReplyBar), findsOneWidget);

      final replyField = find.byType(EditableText);
      expect(replyField, findsOneWidget);
      await tester.enterText(replyField, 'تم إرسال دورية للأمن');
      await tester.pumpAndSettle();

      final sendBtn = find.byType(AppReplyBar);
      expect(sendBtn, findsOneWidget);

      final closeLink = find.text('إغلاق الشكوى برسالة للساكنة');
      await tester.tap(closeLink);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsComplaintsScreen), findsOneWidget);

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.more;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: KmpndiStaffApp(key: UniqueKey()),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsMoreScreen), findsOneWidget);
      expect(find.text('البطاقات'), findsOneWidget);
      expect(find.text('قواعد الزوار'), findsOneWidget);

      final cardsRow = find.text('البطاقات');
      await tester.tap(cardsRow);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsCardsScreen), findsOneWidget);
      expect(find.text('فعّالة'), findsWidgets);
      expect(find.text('بلاغات فقد'), findsOneWidget);
      expect(find.text('محظورة'), findsOneWidget);
      expect(find.text('إصدار بطاقة'), findsOneWidget);

      final monaCardRow = find.text('منى سعيد');
      expect(monaCardRow, findsOneWidget);
      await tester.tap(monaCardRow);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsBlockCardScreen), findsOneWidget);
      expect(find.text('حظر بطاقة'), findsOneWidget);
      expect(find.text('بطاقة منى سعيد'), findsOneWidget);
      expect(find.text('إصدار بطاقة بديلة'), findsOneWidget);
      expect(find.text('حظر البطاقة'), findsOneWidget);

      final blockBtn = find.text('حظر البطاقة');
      await tester.tap(blockBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsCardsScreen), findsOneWidget);

      final issueBtn = find.text('إصدار بطاقة');
      await tester.tap(issueBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsIssueCardScreen), findsOneWidget);
      expect(find.text('الساكن'), findsOneWidget);
      expect(find.text('نوع البطاقة'), findsOneWidget);
      expect(find.text('بطاقة هاتف'), findsOneWidget);
      expect(find.text('بطاقة بلاستيكية'), findsOneWidget);
      expect(find.text('ميدالية ذكية'), findsOneWidget);
      expect(find.text('تفعيل البطاقة'), findsOneWidget);

      final activateBtn = find.text('تفعيل البطاقة');
      await tester.tap(activateBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsCardsScreen), findsOneWidget);

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.inbox;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: KmpndiStaffApp(key: UniqueKey()),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      final lostCardInboxRow = find.text('بلاغ فقد بطاقة');
      expect(lostCardInboxRow, findsOneWidget);
      await tester.tap(lostCardInboxRow);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsBlockCardScreen), findsOneWidget);
      final blockFromInboxBtn = find.text('حظر البطاقة');
      await tester.tap(blockFromInboxBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.more;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: KmpndiStaffApp(key: UniqueKey()),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      final signOutBtn = find.text('تسجيل الخروج');
      expect(signOutBtn, findsOneWidget);
      await tester.tap(signOutBtn);
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الخروج؟'), findsOneWidget);
      final confirmSignOut = find.descendant(
        of: find.byType(AppPrimaryButton),
        matching: find.text('تسجيل الخروج'),
      );
      await tester.tap(confirmSignOut);
      await tester.pumpAndSettle();

      expect(find.byType(RolePickerScreen), findsOneWidget);
    },
  );
}
