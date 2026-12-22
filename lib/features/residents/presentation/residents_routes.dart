import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../gate/presentation/screens/staff_gate_notifications_screen.dart'; //
import 'screens/residents_card_detail/residents_card_detail_page.dart'; //
import 'screens/residents_inbox_category/residents_inbox_category_page.dart'; //
import 'screens/residents_search/residents_search_page.dart'; //
import 'screens/residents_unit_suspension/residents_unit_suspension_page.dart'; //
import '../../../core/config/app_env.dart';
import '../domain/entities/residents_backend_entities.dart';
import 'screens/staff_residents_cards_and_rules_screens.dart';
import 'screens/staff_residents_management_screens.dart';
import 'screens/staff_residents_resident_screen.dart';
import 'screens/staff_residents_screens.dart';

import 'screens/residents_ad_screen.dart';
import 'screens/residents_block_card_screen.dart';
import 'screens/residents_cards_screen.dart';
import 'screens/residents_complaint_screen.dart';
import 'screens/residents_complaints_screen.dart';
import 'screens/residents_edit_rule_screen.dart';
import 'screens/residents_id_review_screen.dart';
import 'screens/residents_issue_card_screen.dart';
import 'screens/residents_inbox_screen.dart';
import 'screens/residents_list_screen.dart';
import 'screens/residents_more_screen.dart';
import 'screens/residents_owner_record_screen.dart';
import 'screens/residents_registration_screen.dart';
import 'screens/residents_permissions_screen.dart';
import 'screens/residents_reject_screen.dart';
import 'screens/residents_resident_screen.dart';
import 'screens/residents_restrict_screen.dart';
import 'screens/residents_rules_screen.dart';
import 'screens/staff_residents_rules_screen.dart';
import 'screens/residents_suspend_screen.dart';
import 'screens/residents_tenant_record_screen.dart';
import 'screens/residents_tenant_request_screen.dart';
import 'screens/residents_transfer_buyer_screen.dart';
import 'screens/residents_transfer_contract_screen.dart';
import 'screens/residents_transfer_seller_screen.dart';
import 'screens/residents_unit_screen.dart';
import 'screens/residents_units_screen.dart';

abstract final class ResidentsRoutes {
  static const String inbox = '/residents/inbox';
  static const String residents = '/residents/residents';
  static const String units = '/residents/units';
  static const String complaints = '/residents/complaints';
  static const String more = '/residents/more';
  static const String cardsSegment = 'cards';
  static const String cards = '$more/$cardsSegment';
  static const String issueCardSegment = 'issue';
  static const String issueCard = '$cards/$issueCardSegment';
  static const String blockCardSegment = 'block/:$idParam';
  static const String cardDetailSegment = 'card/:$idParam'; //
  static const String complaintSegment = 'complaint/:$idParam';
  static const String rulesSegment = 'visitor-rules';
  static const String rules = '$more/$rulesSegment';
  static const String ruleSegment = 'rule/:$idParam';
  static const String residentSegment = 'resident/:$idParam';
  static const String restrictSegment = 'restrict';
  static const String permissionsSegment = 'permissions';
  static const String unitSegment = 'unit/:$idParam';
  static const String ownerSegment = 'owner';
  static const String tenantSegment = 'tenant';
  static const String suspendSegment = 'suspend';
  static const String tenantRequestSegment = 'tenant-request/:$idParam';
  static const String adSegment = 'ad/:$idParam';
  static const String transferSegment = 'transfer';
  static const String buyerSegment = 'buyer';
  static const String contractSegment = 'contract';
  static const String idParam = 'id';
  static const String notificationsSegment = 'notifications'; //
  static const String inboxCategorySegment = 'category/:$idParam'; //
  static const String notifications = '$inbox/$notificationsSegment'; //
  static const String registrationSegment = 'registration/:$idParam';
  static const String idReviewSegment = 'id-review';
  static const String rejectSegment = 'reject';

  static String registration(String id) => '$inbox/registration/$id';

  static String idReview(String id) => '${registration(id)}/$idReviewSegment';

  static String reject(String id) => '${idReview(id)}/$rejectSegment';

  static String resident(String id) => '$residents/resident/$id';

  static String restrict(String id) => '${resident(id)}/$restrictSegment';

  static String permissions(String id) => '${resident(id)}/$permissionsSegment';

  static String unit(String id) => '$units/unit/$id';

  static String owner(String unitId) => '${unit(unitId)}/$ownerSegment';

  static String tenant(String unitId) => '${unit(unitId)}/$tenantSegment';

  static String suspend(String unitId) => '${unit(unitId)}/$suspendSegment';

  static String tenantRequest(String id) => '$inbox/tenant-request/$id';

  static String ad(String id) => '$inbox/ad/$id';

  static String inboxCategory(String kind) => '$inbox/category/$kind'; //

  static String complaint(String id) => '$complaints/complaint/$id';

  static String blockCard(String id) => '$cards/block/$id';

  static String cardDetail(String id) => '$cards/card/$id'; //

  static String inboxBlockCard(String id) => '$inbox/block/$id';

  static String editRule(String id) => '$rules/rule/$id';

  static String transfer(String unitId) => '${unit(unitId)}/$transferSegment';

  static String transferBuyer(String unitId) =>
      '${transfer(unitId)}/$buyerSegment';

  static String transferContract(String unitId) =>
      '${transferBuyer(unitId)}/$contractSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'inbox':
        return AppEnv.hasBackend
            ? const StaffResidentsInboxScreen()
            : const ResidentsInboxScreen();
      case 'residents':
        return AppEnv.hasBackend
            ? const ResidentsSearchPage() //
            : const ResidentsListScreen();
      case 'units':
        return AppEnv.hasBackend
            ? const StaffResidentsUnitsScreen()
            : const ResidentsUnitsScreen();
      case 'complaints':
        return AppEnv.hasBackend
            ? const StaffResidentsComplaintsScreen()
            : const ResidentsComplaintsScreen();
      case 'more':
        return const ResidentsMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'inbox' => [
          _blockCardRoute(rootNavigatorKey),
          GoRoute( //
            path: inboxCategorySegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => //
                ResidentsInboxCategoryPage(kind: _id(state)), //
          ), //
          GoRoute( //
            path: notificationsSegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => const StaffGateNotificationsScreen(), //
          ), //
          GoRoute(
            path: adSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffResidentsAdScreen(adId: _id(state))
                : ResidentsAdScreen(adId: _id(state)),
          ),
          GoRoute(
            path: tenantRequestSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffResidentsTenantRequestScreen(requestId: _id(state))
                : ResidentsTenantRequestScreen(requestId: _id(state)),
          ),
          GoRoute(
            path: registrationSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffResidentsIdReviewScreen(registrationId: _id(state))
                : ResidentsRegistrationScreen(registrationId: _id(state)),
            routes: [
              GoRoute(
                path: idReviewSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) =>
                    ResidentsIdReviewScreen(registrationId: _id(state)),
                routes: [
                  GoRoute(
                    path: rejectSegment,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final review = state.extra;
                      return review is RegistrationReviewEntity
                          ? StaffResidentsRejectScreen(review: review)
                          : ResidentsRejectScreen(registrationId: _id(state));
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      'residents' => [
          GoRoute(
            path: residentSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final rawId = _id(state);
              final profileId = int.tryParse(rawId);
              if (AppEnv.hasBackend && profileId != null) {
                return StaffResidentsResidentScreen(profileId: profileId);
              }
              return ResidentsResidentScreen(residentId: rawId);
            },
            routes: [
              GoRoute(
                path: restrictSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final rawId = _id(state);
                  final profileId = int.tryParse(rawId);
                  if (AppEnv.hasBackend && profileId != null) {
                    return StaffResidentsRestrictScreen(profileId: profileId);
                  }
                  return ResidentsRestrictScreen(residentId: rawId);
                },
              ),
              GoRoute(
                path: permissionsSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final rawId = _id(state);
                  final profileId = int.tryParse(rawId);
                  if (AppEnv.hasBackend && profileId != null) {
                    return StaffResidentsPermissionsScreen(
                        profileId: profileId);
                  }
                  return ResidentsPermissionsScreen(residentId: rawId);
                },
              ),
            ],
          ),
        ],
      'units' => [
          GoRoute(
            path: unitSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final rawId = _id(state);
              final unitId = int.tryParse(rawId);
              final extra = state.extra;
              if (AppEnv.hasBackend && unitId != null) {
                return StaffResidentsUnitScreen(
                  unitId: unitId,
                  unitRow: extra is UnitRowEntity ? extra : null,
                );
              }
              return ResidentsUnitScreen(unitId: rawId);
            },
            routes: [
              GoRoute(
                path: ownerSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final profileId = state.extra;
                  if (AppEnv.hasBackend && profileId is int) {
                    return StaffResidentsOwnerRecordScreen(
                        profileId: profileId);
                  }
                  return ResidentsOwnerRecordScreen(unitId: _id(state));
                },
              ),
              GoRoute(
                path: tenantSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final profileId = state.extra;
                  if (AppEnv.hasBackend && profileId is int) {
                    return StaffResidentsTenantRecordScreen(
                        profileId: profileId);
                  }
                  return ResidentsTenantRecordScreen(unitId: _id(state));
                },
              ),
              GoRoute(
                path: suspendSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final rawId = _id(state);
                  final unitId = int.tryParse(rawId);
                  final extra = state.extra;
                  if (AppEnv.hasBackend && unitId != null) {
                    return ResidentsUnitSuspensionPage( //
                      unitId: unitId,
                      unitRow: extra is UnitRowEntity ? extra : null,
                    );
                  }
                  return ResidentsSuspendScreen(unitId: rawId);
                },
              ),
              GoRoute(
                path: transferSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) =>
                    ResidentsTransferSellerScreen(unitId: _id(state)),
                routes: [
                  GoRoute(
                    path: buyerSegment,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        ResidentsTransferBuyerScreen(unitId: _id(state)),
                    routes: [
                      GoRoute(
                        path: contractSegment,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) =>
                            ResidentsTransferContractScreen(unitId: _id(state)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      'complaints' => [
          GoRoute(
            path: complaintSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final complaint = state.extra;
              return complaint is ComplaintRowEntity
                  ? StaffResidentsComplaintScreen(complaint: complaint)
                  : ResidentsComplaintScreen(complaintId: _id(state));
            },
          ),
        ],
      'more' => [
          GoRoute(
            path: cardsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffResidentsCardsScreen()
                : const ResidentsCardsScreen(),
            routes: [
              GoRoute(
                path: issueCardSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? const StaffResidentsIssueCardScreen()
                    : const ResidentsIssueCardScreen(),
              ),
              _blockCardRoute(rootNavigatorKey),
              GoRoute( //
                path: cardDetailSegment, //
                parentNavigatorKey: rootNavigatorKey, //
                builder: (context, state) => ResidentsCardDetailPage( //
                    card: state.extra! as ResidentCardRowEntity), //
              ), //
            ],
          ),
          GoRoute(
            path: rulesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffResidentsRulesScreen()
                : const ResidentsRulesScreen(),
            routes: [
              GoRoute(
                path: ruleSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final extra = state.extra;
                  if (AppEnv.hasBackend) {
                    return StaffResidentsEditRuleScreen(
                      ruleKind: _id(state),
                      initialRule: extra is VisitorRuleEntity ? extra : null,
                    );
                  }
                  return ResidentsEditRuleScreen(ruleId: _id(state));
                },
              ),
            ],
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _blockCardRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: blockCardSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          if (AppEnv.hasBackend) {
            return StaffResidentsBlockCardScreen(
              credentialId: _id(state),
              card: extra is ResidentCardRowEntity ? extra : null,
            );
          }
          return ResidentsBlockCardScreen(cardId: _id(state));
        },
      );
}
