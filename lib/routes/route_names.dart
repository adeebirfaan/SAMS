// RouteNames — all named routes for SAMS
// Each constant maps to a Page class from PKG-SAMS-001 through PKG-SAMS-007
class RouteNames {
  RouteNames._();

  // Auth & Access [PKG-SAMS-001]
  static const String splash                    = '/';
  static const String login                     = '/login';
  static const String register                  = '/register';
  static const String profile                   = '/profile';

  // Dashboards [PKG-SAMS-001]
  static const String studentDashboard          = '/student-dashboard';
  static const String lecturerDashboard         = '/lecturer-dashboard';
  static const String facultyRegistrarDashboard = '/registrar-dashboard';
  static const String treasuryDashboard         = '/treasury-dashboard';
  static const String pusatAdabDashboard        = '/pusat-adab-dashboard';

  // Academic Access [PKG-SAMS-002]
  static const String academicAccessCheck       = '/academic-access-check';
  static const String accessRestricted          = '/access-restricted';
  static const String serverTimeoutError        = '/server-timeout-error';

  // Registration [PKG-SAMS-003]
  static const String openRegistration          = '/open-registration';
  static const String subjectSelection          = '/subject-selection';
  static const String registrationConfirmation  = '/registration-confirmation';
  static const String registrationStatus        = '/registration-status';
  static const String pendingRegistration       = '/pending-registration';
  static const String rejectRegistration        = '/reject-registration';

  // Subjects [PKG-SAMS-004]
  static const String academicProgress          = '/academic-progress';
  static const String subjectMonitoring         = '/subject-monitoring';
  static const String studentSubjectRecord      = '/student-subject-record';
  static const String editSubjectRecord         = '/edit-subject-record';
  static const String subjectError              = '/subject-error';
  static const String curriculumProgress        = '/curriculum-progress';

  // Curriculum Activities [PKG-SAMS-005]
  static const String curriculumActivityList    = '/curriculum-activity-list';
  static const String activityDetail            = '/activity-detail';
  static const String joinActivity              = '/join-activity';
  static const String claimHourRequest          = '/claim-hour-request';
  static const String curriculumRecord          = '/curriculum-record';
  static const String claimStatus               = '/claim-status';
  static const String pusatAdabClaimReview      = '/pusat-adab-claim-review';
  static const String activityFullError         = '/activity-full-error';
  static const String scheduleConflictError     = '/schedule-conflict-error';
  static const String fullCreditError           = '/full-credit-error';

  // Attendance [PKG-SAMS-006]
  static const String attendanceSession         = '/attendance-session';
  static const String attendanceCheckIn         = '/attendance-check-in';
  static const String generateAttendanceCode    = '/generate-attendance-code';
  static const String locationVerification      = '/location-verification';
  static const String attendanceSuccess         = '/attendance-success';
  static const String confirmAttendance         = '/confirm-attendance';
  static const String attendanceRecord          = '/attendance-record';
  static const String attendanceSummary         = '/attendance-summary';
  static const String attendanceError           = '/attendance-error';

  // Tuition Fees [PKG-SAMS-007]
  static const String tuitionDashboard          = '/tuition-dashboard';
  static const String paymentForm               = '/payment-form';
  static const String confirmPayment            = '/confirm-payment';
  static const String paymentHistory            = '/payment-history';
  static const String paymentNotification       = '/payment-notification';
  static const String paymentNotificationDetail = '/payment-notification-detail';
  static const String paymentError              = '/payment-error';
}
