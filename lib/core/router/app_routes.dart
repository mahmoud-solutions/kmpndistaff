import '../roles/staff_role.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';

  /// Backend sign-in (the server decides the role): phone, then code.
  static const String signIn = '/sign-in';
  static const String signInCode = '/sign-in/code';
  static const String rolePicker = '/';
  static const String designComponents = '/design-components';
  static const String roleParam = 'role';
  static const String login = '/login/:$roleParam';
  static const String otp = '/otp/:$roleParam';
  static const String shiftStart = '/shift-start/:$roleParam';
  static const String shiftEnd = '/shift-end/:$roleParam';
  static const String breakTime = '/break/:$roleParam';

  static String signInCodeFor({
    required String phone,
    required int resendAfterSeconds,
  }) =>
      Uri(
        path: signInCode,
        queryParameters: {
          'phone': phone,
          'resend': '$resendAfterSeconds',
        },
      ).toString();

  static String loginFor(StaffRole role) => '/login/${role.path}';

  static String otpFor(StaffRole role) => '/otp/${role.path}';

  static String shiftStartFor(StaffRole role) => '/shift-start/${role.path}';

  static String shiftEndFor(StaffRole role) => '/shift-end/${role.path}';

  static String breakFor(StaffRole role) => '/break/${role.path}';
}
