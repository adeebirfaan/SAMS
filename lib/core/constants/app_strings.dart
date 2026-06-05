// AppStrings [ADDITION - not in SDD]
// UI string constants matching exact error/success messages
// specified in the SRS use case descriptions.
class AppStrings {
  static const String invalidEmailOrPassword = 'Invalid email or password. Please try again.';
  static const String profileUpdated = 'Profile Updated';
  static const String accessRestrictedMessage =
      'Access to academic activities is blocked due to unpaid tuition fees. '
      'Please navigate to the Payment module to settle your outstanding balance.';
  static const String serverTimeoutMessage =
      'Unable to verify financial clearance at this time. '
      'Please try again later or contact the IT Helpdesk.';
  static const String registrationSuccess = 'Registration Successful';
  static const String attendanceRecordedSuccess = 'Attendance recorded successfully.';
  static const String paymentRecordedSuccess = 'Payment recorded successfully.';
  static const String activityRoomFull = 'Sorry, the activity room is full';
  static const String registrationClosed =
      'Registration Closed. The activity registration period has expired. '
      'Please wait for the next registration period to open.';
  static const String fullCreditMessage =
      'Full activity credit. You already have enough curriculum activity credits '
      'and cannot register for additional activities.';
}
