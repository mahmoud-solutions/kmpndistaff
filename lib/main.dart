import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_env.dart';
import 'core/di/service_locator.dart';
import 'core/helpers/helper_functions.dart';
import 'core/localization/app_locales.dart';
import 'core/localization/locale_keys.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_icons.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/widgets/app_choice_data.dart';
import 'features/announcements/presentation/widgets/announcements_new/announcements_audience_sheet_widget.dart';
import 'features/tech/presentation/widgets/tech_tasks/tech_tasks_availability_sheet_widget.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  if (AppEnv.hasBackend) {
    await Supabase.initialize(
      url: AppEnv.supabaseUrl,
      publishableKey: AppEnv.supabaseAnonKey,
    );
    setupServiceLocator();
  }

  var isDark = true; //
  var isEnglish = false;
  var showConfirm = false;
  var showAvailability = false;
  var showCloseConfirm = false;
  var showTransferConfirm = false;
  var showAudience = false;
  var showIssueConfirm = false;
  var showStopConfirm = false;

  final configFile = File('/tmp/kmpndi_config.json');
  if (configFile.existsSync()) {
    try {
      final content = configFile.readAsStringSync();
      final map = jsonDecode(content) as Map<String, dynamic>;
      if (map['route'] is String) {
        initialAppRoute = map['route'] as String;
      }
      if (map['isDark'] is bool) {
        isDark = map['isDark'] as bool;
      }
      if (map['isEnglish'] is bool) {
        isEnglish = map['isEnglish'] as bool;
      }
      if (map['showConfirm'] is bool) {
        showConfirm = map['showConfirm'] as bool;
      }
      if (map['showAvailability'] is bool) {
        showAvailability = map['showAvailability'] as bool;
      }
      if (map['showCloseConfirm'] is bool) {
        showCloseConfirm = map['showCloseConfirm'] as bool;
      }
      if (map['showTransferConfirm'] is bool) {
        showTransferConfirm = map['showTransferConfirm'] as bool;
      }
      if (map['showAudience'] is bool) {
        showAudience = map['showAudience'] as bool;
      }
      if (map['showIssueConfirm'] is bool) {
        showIssueConfirm = map['showIssueConfirm'] as bool;
      }
      if (map['showStopConfirm'] is bool) {
        showStopConfirm = map['showStopConfirm'] as bool;
      }
    } catch (_) {}
  }

  for (final arg in args) {
    if (arg.startsWith('route=')) {
      initialAppRoute = arg.substring(6);
    }
    if (arg == 'dark=true') isDark = true;
    if (arg == 'dark=false') isDark = false;
    if (arg == 'en=true') isEnglish = true;
    if (arg == 'en=false') isEnglish = false;
    if (arg == 'confirm=true') showConfirm = true;
    if (arg == 'availability=true') showAvailability = true;
    if (arg == 'closeConfirm=true') showCloseConfirm = true;
    if (arg == 'transferConfirm=true') showTransferConfirm = true;
    if (arg == 'audience=true') showAudience = true;
    if (arg == 'issueConfirm=true') showIssueConfirm = true;
    if (arg == 'stopConfirm=true') showStopConfirm = true;
  }

  AppThemeController.instance.value = isDark ? ThemeMode.dark : ThemeMode.light;

  final defaultLocale = isEnglish ? AppLocales.english : AppLocales.arabic;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('locale', isEnglish ? 'en' : 'ar');
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.translationsPath,
      fallbackLocale: defaultLocale,
      startLocale: defaultLocale,
      child: const KmpndiStaffApp(),
    ),
  );

  if (showConfirm) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          showAppConfirmSheet(
            ctx,
            icon: AppIcons.siren,
            title: LocaleKeys.emergencyDeclareConfirmTitle.tr(),
            message: LocaleKeys.emergencyDeclareConfirmLine.tr(),
            confirmLabel: LocaleKeys.emergencyDeclareConfirm.tr(),
            confirmIcon: AppIcons.siren,
          );
        }
      });
    });
  }

  if (showAvailability) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          showAppFloatingSheet<void>(
            ctx,
            builder: (sheetContext) => TechTasksAvailabilitySheetWidget(
              reasons: [
                AppChoiceData(
                  icon: AppIcons.coffee,
                  title: LocaleKeys.techAvailabilityBreak.tr(),
                  line: LocaleKeys.techAvailabilityBreakLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.truck,
                  title: LocaleKeys.techAvailabilityOutside.tr(),
                  line: LocaleKeys.techAvailabilityOutsideLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.logOut,
                  title: LocaleKeys.techAvailabilityShiftOver.tr(),
                  line: LocaleKeys.techAvailabilityShiftOverLine.tr(),
                ),
              ],
              line: LocaleKeys.techSampleAvailabilityLine.tr(),
              onStopPressed: () => Navigator.pop(sheetContext),
              onCancelPressed: () => Navigator.pop(sheetContext),
            ),
          );
        }
      });
    });
  }

  if (showCloseConfirm) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          final facilityName = LocaleKeys.facilitiesSampleTennis.tr();
          showAppConfirmSheet(
            ctx,
            icon: AppIcons.lock,
            title: LocaleKeys.facilitiesCloseConfirmTitle.tr(
              namedArgs: {
                'facility': facilityName,
                'range': formatTimeRange('08:00', '12:00')
              },
            ),
            message: LocaleKeys.facilitiesCloseConfirmLine.tr(),
            confirmLabel: LocaleKeys.facilitiesCloseConfirm.tr(),
            confirmIcon: AppIcons.lock,
            cancelLabel: LocaleKeys.commonBack.tr(),
          );
        }
      });
    });
  }

  if (showTransferConfirm) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          showAppConfirmSheet(
            ctx,
            icon: AppIcons.repeat,
            title: LocaleKeys.residentsTransferConfirmTitle.tr(
              namedArgs: {
                'unit': LocaleKeys.residentsSampleFlat5bName.tr(),
                'name': LocaleKeys.residentsSampleHishamName.tr(),
              },
            ),
            message: LocaleKeys.residentsTransferConfirmLine.tr(
              namedArgs: {
                'date': LocaleKeys.residentsSampleNov1.tr(),
                'seller': LocaleKeys.residentsSampleNaderName.tr(),
                'tenant': LocaleKeys.residentsSampleKarimName.tr(),
              },
            ),
            confirmLabel: LocaleKeys.residentsTransferConfirm.tr(),
            confirmIcon: AppIcons.check,
            cancelLabel: LocaleKeys.commonBack.tr(),
          );
        }
      });
    });
  }

  if (showAudience) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          showAppFloatingSheet<void>(
            ctx,
            builder: (sheetContext) => AnnouncementsAudienceSheetWidget(
              audiences: [
                AppChoiceData(
                  icon: AppIcons.users,
                  title: LocaleKeys.announcementsNewAllResidents.tr(),
                  line: LocaleKeys.announcementsAudienceResidentsCount
                      .tr(namedArgs: {'count': '1240'}),
                ),
                AppChoiceData(
                  icon: AppIcons.map,
                  title: LocaleKeys.announcementsAudienceArea.tr(),
                  line: LocaleKeys.announcementsAudienceAreaLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.building,
                  title: LocaleKeys.announcementsAudienceBuilding.tr(),
                  line: LocaleKeys.announcementsAudienceBuildingLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.keyRound,
                  title: LocaleKeys.announcementsAudienceOwners.tr(),
                  line: LocaleKeys.announcementsAudienceOwnersLine
                      .tr(namedArgs: {'count': '820'}),
                ),
                AppChoiceData(
                  icon: AppIcons.user,
                  title: LocaleKeys.announcementsAudienceTenants.tr(),
                  line: LocaleKeys.announcementsAudienceTenantsLine
                      .tr(namedArgs: {'count': '420'}),
                ),
              ],
              onConfirmPressed: () => Navigator.pop(sheetContext),
            ),
          );
        }
      });
    });
  }

  if (showIssueConfirm) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          showAppConfirmSheet(
            ctx,
            icon: AppIcons.filePlus,
            title: LocaleKeys.financeIssueConfirmTitle
                .tr(namedArgs: {'count': '312'}),
            message: LocaleKeys.financeIssueConfirmLine.tr(),
            confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
            confirmIcon: AppIcons.check,
            cancelLabel: LocaleKeys.commonBack.tr(),
          );
        }
      });
    });
  }

  if (showStopConfirm) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          final name = LocaleKeys.adminSampleMahmoudName.tr();
          showAppConfirmSheet(
            ctx,
            icon: AppIcons.ban,
            title:
                LocaleKeys.adminProfileStopTitle.tr(namedArgs: {'name': name}),
            message: LocaleKeys.adminProfileStopLine.tr(),
            confirmLabel: LocaleKeys.adminProfileStop.tr(),
            confirmIcon: AppIcons.ban,
            cancelLabel: LocaleKeys.commonBack.tr(),
          );
        }
      });
    });
  }
}
