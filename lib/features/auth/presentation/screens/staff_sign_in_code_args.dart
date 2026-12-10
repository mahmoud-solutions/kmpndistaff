/// Passed from the phone screen to the code screen (GoRouter `extra`).
class StaffSignInCodeArgs {
  const StaffSignInCodeArgs({
    required this.phone,
    required this.resendAfterSeconds,
  });

  /// `201xxxxxxxxx`.
  final String phone;
  final int resendAfterSeconds;
}
