import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_info_card.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/features/announcements/presentation/announcements_routes.dart';
import 'package:kmpndi_staff/features/announcements/presentation/screens/announcements_home_screen.dart';
import 'package:kmpndi_staff/features/announcements/presentation/screens/announcements_list_screen.dart';
import 'package:kmpndi_staff/features/announcements/presentation/screens/announcements_more_screen.dart';
import 'package:kmpndi_staff/features/announcements/presentation/screens/announcements_new_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/residents_routes.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_edit_rule_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_rules_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    EasyLocalization.logger.enableLevels = [];
  });

  setUp(() {
    rootNavigatorKey = GlobalKey<NavigatorState>();
    initialAppRoute = ResidentsRoutes.rules;
  });

  testWidgets(
    'v32: visitor rules + announcements officer (home, new, audience sheet, list, more)',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.rules;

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

      // 1. Visitor Rules screen
      expect(find.byType(ResidentsRulesScreen), findsOneWidget);
      expect(find.text(LocaleKeys.residentsRulesVisitors.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.residentsRulesWorkers.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.residentsRulesDelivery.tr()), findsOneWidget);
      expect(
          find.text(LocaleKeys.residentsRulesBlockedDays.tr()), findsOneWidget);

      // Tap on Visitors rule row -> navigates to Edit Rule
      await tester.tap(find.text(LocaleKeys.residentsRulesVisitors.tr()));
      await tester.pumpAndSettle();

      // 2. Edit Rule screen
      expect(find.byType(ResidentsEditRuleScreen), findsOneWidget);
      expect(
          find.text(LocaleKeys.residentsRulesEditTitle.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.residentsRulesHours12.tr()), findsOneWidget);
      expect(find.byType(AppDarkInfoCard), findsOneWidget);
      expect(find.text(LocaleKeys.residentsRulesSave.tr()), findsOneWidget);

      // Tap Save rule -> pops back to Visitor Rules
      await tester.tap(find.text(LocaleKeys.residentsRulesSave.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsRulesScreen), findsOneWidget);
      expect(find.text(LocaleKeys.residentsRulesVisitors.tr()), findsOneWidget);

      // 3. Navigate to Announcements Officer Home
      rootNavigatorKey.currentContext!.go(AnnouncementsRoutes.home);
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsHomeScreen), findsOneWidget);
      expect(find.text(LocaleKeys.announcementsHomeRoleTitle.tr()),
          findsOneWidget);
      expect(find.text(LocaleKeys.announcementsHomeScheduled.tr()),
          findsOneWidget);
      expect(
          find.text(LocaleKeys.announcementsHomeReadRate.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.announcementsHomePublishingSoon.tr()),
          findsOneWidget);
      expect(find.text(LocaleKeys.announcementsHomePublishNow.tr()),
          findsOneWidget);
      expect(find.text(LocaleKeys.announcementsHomeNew.tr()), findsOneWidget);

      // 4. Tap New Announcement button
      await tester.tap(find.text(LocaleKeys.announcementsHomeNew.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsNewScreen), findsOneWidget);
      expect(find.text(LocaleKeys.announcementsNewType.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.announcementsNewAlert.tr()), findsOneWidget);
      expect(
          find.text(LocaleKeys.announcementsNewPreview.tr()), findsOneWidget);
      expect(
          find.text(LocaleKeys.announcementsNewPublish.tr()), findsOneWidget);

      // 5. Tap on read-only Audience field to open floating sheet
      await tester.tap(find.text(LocaleKeys.announcementsNewAllResidents.tr()));
      await tester.pumpAndSettle();

      expect(find.text(LocaleKeys.announcementsAudienceTitle.tr()),
          findsOneWidget);
      expect(find.byType(AppSelectionCard), findsNWidgets(5));
      expect(find.text(LocaleKeys.announcementsAudienceConfirm.tr()),
          findsOneWidget);

      // Pick audience option and confirm
      await tester.tap(find.text(LocaleKeys.announcementsAudienceArea.tr()));
      await tester.pumpAndSettle();

      await tester.tap(find.text(LocaleKeys.announcementsAudienceConfirm.tr()));
      await tester.pumpAndSettle();

      expect(
          find.text(LocaleKeys.announcementsAudienceTitle.tr()), findsNothing);
      expect(
          find.text(LocaleKeys.announcementsNewPublish.tr()), findsOneWidget);

      // 6. Tap Publish -> navigates to posts (List tab)
      await tester.tap(find.text(LocaleKeys.announcementsNewPublish.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsListScreen), findsOneWidget);
      expect(find.text(LocaleKeys.announcementsListTitle.tr()), findsWidgets);
      expect(find.text(LocaleKeys.announcementsListPublished.tr()),
          findsOneWidget);
      expect(find.text(LocaleKeys.announcementsSampleElevators.tr()),
          findsOneWidget);
      expect(find.text(LocaleKeys.announcementsSampleFamilyDay.tr()),
          findsOneWidget);

      // 7. More tab
      rootNavigatorKey.currentContext!.go('/announcements/more');
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsMoreScreen), findsOneWidget);
      expect(find.text(LocaleKeys.commonMore.tr()), findsWidgets);
      expect(find.text(LocaleKeys.commonSignOut.tr()), findsOneWidget);
    },
  );
}
