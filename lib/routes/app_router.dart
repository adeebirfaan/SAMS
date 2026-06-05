import 'package:go_router/go_router.dart';
import '../models/subject.dart';
import '../models/curriculum_activity.dart';
import '../pages/manage_user_access/splash_page.dart';
import '../pages/manage_user_access/login_page.dart';
import '../pages/manage_user_access/register_page.dart';
import '../pages/manage_user_access/profile_page.dart';
import '../pages/manage_user_access/student_dashboard_page.dart';
import '../pages/manage_user_access/lecturer_dashboard_page.dart';
import '../pages/manage_user_access/faculty_registrar_dashboard_page.dart';
import '../pages/manage_user_access/treasury_dashboard_page.dart';
import '../pages/manage_user_access/pusat_adab_dashboard_page.dart';
import '../pages/manage_academic_access/academic_access_check_page.dart';
import '../pages/manage_academic_access/access_restricted_page.dart';
import '../pages/manage_academic_access/server_timeout_error_page.dart';
import '../pages/manage_registration/open_registration_page.dart';
import '../pages/manage_registration/subject_selection_page.dart';
import '../pages/manage_registration/registration_confirmation_page.dart';
import '../pages/manage_registration/registration_status_page.dart';
import '../pages/manage_registration/pending_registration_page.dart';
import '../pages/manage_registration/reject_registration_page.dart';
import '../pages/manage_subjects/academic_progress_page.dart';
import '../pages/manage_subjects/subject_monitoring_page.dart';
import '../pages/manage_subjects/student_subject_record_page.dart';
import '../pages/manage_subjects/edit_subject_record_page.dart';
import '../pages/manage_subjects/subject_error_page.dart';
import '../pages/manage_subjects/curriculum_progress_page.dart';
import '../pages/manage_curriculum_activities/curriculum_activity_list_page.dart';
import '../pages/manage_curriculum_activities/activity_detail_page.dart';
import '../pages/manage_curriculum_activities/join_activity_page.dart';
import '../pages/manage_curriculum_activities/claim_hour_request_page.dart';
import '../pages/manage_curriculum_activities/curriculum_record_page.dart';
import '../pages/manage_curriculum_activities/claim_status_page.dart';
import '../pages/manage_curriculum_activities/pusat_adab_claim_review_page.dart';
import '../pages/manage_curriculum_activities/activity_full_error_page.dart';
import '../pages/manage_curriculum_activities/schedule_conflict_error_page.dart';
import '../pages/manage_curriculum_activities/full_credit_error_page.dart';
import '../pages/manage_tuition_fees/tuition_dashboard_page.dart';
import '../pages/manage_tuition_fees/payment_form_page.dart';
import '../pages/manage_tuition_fees/confirm_payment_page.dart';
import '../pages/manage_tuition_fees/payment_history_page.dart';
import '../pages/manage_tuition_fees/payment_notification_page.dart';
import '../pages/manage_tuition_fees/payment_notification_detail_page.dart';
import '../pages/manage_tuition_fees/payment_error_page.dart';
import '../pages/manage_attendance/generate_attendance_code_page.dart';
import '../pages/manage_attendance/attendance_session_page.dart';
import '../pages/manage_attendance/attendance_check_in_page.dart';
import '../pages/manage_attendance/location_verification_page.dart';
import '../pages/manage_attendance/confirm_attendance_page.dart';
import '../pages/manage_attendance/attendance_success_page.dart';
import '../pages/manage_attendance/attendance_error_page.dart';
import '../pages/manage_attendance/attendance_record_page.dart';
import '../pages/manage_attendance/attendance_summary_page.dart';
import 'route_names.dart';

// AppRouter — Implements routing logic for all MapsToDashboard(),
// routeByRole(), and MapsToModule() methods described across SDD controllers.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RouteNames.splash,
    routes: [
      // ── Auth & Splash ──────────────────────────────────────────────
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.profile,
        builder: (context, state) {
          final userID = state.extra as int? ?? 0;
          return ProfilePage(userID: userID);
        },
      ),

      // ── Dashboards ─────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.studentDashboard,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return StudentDashboardPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.lecturerDashboard,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return LecturerDashboardPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.facultyRegistrarDashboard,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return FacultyRegistrarDashboardPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.treasuryDashboard,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return TreasuryDashboardPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.pusatAdabDashboard,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PusatAdabDashboardPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),

      // ── Academic Access [PKG-SAMS-002] ─────────────────────────────
      GoRoute(
        path: RouteNames.academicAccessCheck,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AcademicAccessCheckPage(
            userID: args['userID'] as int? ?? 0,
            targetRoute: args['targetRoute'] as String? ??
                RouteNames.studentDashboard,
          );
        },
      ),
      GoRoute(
        path: RouteNames.accessRestricted,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AccessRestrictedPage(
            userID: args['userID'] as int? ?? 0,
            outstandingAmount:
                args['outstandingAmount'] as double? ?? 0.0,
            restrictionReason:
                args['restrictionReason'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.serverTimeoutError,
        builder: (context, state) => const ServerTimeoutErrorPage(),
      ),

      // ── Registration [PKG-SAMS-003] ────────────────────────────────
      GoRoute(
        path: RouteNames.openRegistration,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return OpenRegistrationPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.subjectSelection,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return SubjectSelectionPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.registrationConfirmation,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          final subjectMaps =
              (args['subjects'] as List<dynamic>? ?? [])
                  .cast<Map<String, dynamic>>();
          return RegistrationConfirmationPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            selectedSubjectIDs:
                (args['selectedSubjectIDs'] as List<dynamic>? ?? [])
                    .cast<int>(),
            subjects: subjectMaps
                .map((m) => Subject.fromMap(m))
                .toList(),
          );
        },
      ),
      GoRoute(
        path: RouteNames.registrationStatus,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return RegistrationStatusPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.pendingRegistration,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PendingRegistrationPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.rejectRegistration,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return RejectRegistrationPage(
            registrationID: args['registrationID'] as int? ?? 0,
            studentID: args['studentID'] as int? ?? 0,
            registrarID: args['registrarID'] as int? ?? 0,
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),

      // ── Subjects [PKG-SAMS-004] ────────────────────────────────────
      GoRoute(
        path: RouteNames.academicProgress,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AcademicProgressPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.subjectMonitoring,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return SubjectMonitoringPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.studentSubjectRecord,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return StudentSubjectRecordPage(
            studentID: args['studentID'] as int? ?? 0,
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.editSubjectRecord,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          final subjectMap =
              args['subject'] as Map<String, dynamic>? ?? {};
          return EditSubjectRecordPage(
            subject: Subject.fromMap(subjectMap),
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            studentID: args['studentID'] as int? ?? 0,
          );
        },
      ),
      GoRoute(
        path: RouteNames.subjectError,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return SubjectErrorPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            message: args['message'] as String?,
          );
        },
      ),
      GoRoute(
        path: RouteNames.curriculumProgress,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return CurriculumProgressPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),

      // ── Curriculum Activities [PKG-SAMS-005] ───────────────────────
      GoRoute(
        path: RouteNames.curriculumActivityList,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return CurriculumActivityListPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.activityDetail,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ActivityDetailPage(
            activityID: args['activityID'] as int? ?? 0,
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.joinActivity,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          final actMap =
              args['activity'] as Map<String, dynamic>? ?? {};
          return JoinActivityPage(
            activityID: args['activityID'] as int? ?? 0,
            activity: CurriculumActivity.fromMap(actMap),
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.claimHourRequest,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ClaimHourRequestPage(
            activityID: args['activityID'] as int? ?? 0,
            creditHour: args['creditHour'] as int? ?? 1,
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.curriculumRecord,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return CurriculumRecordPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.claimStatus,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ClaimStatusPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.pusatAdabClaimReview,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PusatAdabClaimReviewPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.activityFullError,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ActivityFullErrorPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.scheduleConflictError,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ScheduleConflictErrorPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.fullCreditError,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return FullCreditErrorPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),

      // ── Tuition Fees [PKG-SAMS-007] ────────────────────────────────
      GoRoute(
        path: RouteNames.tuitionDashboard,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return TuitionDashboardPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.paymentForm,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PaymentFormPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            outstandingAmount:
                (args['outstandingAmount'] as num?)?.toDouble() ?? 0.0,
          );
        },
      ),
      GoRoute(
        path: RouteNames.confirmPayment,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ConfirmPaymentPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            amount: (args['amount'] as num?)?.toDouble() ?? 0.0,
            paymentMethod:
                args['paymentMethod'] as String? ?? '',
            referenceNumber:
                args['referenceNumber'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.paymentHistory,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PaymentHistoryPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.paymentNotification,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PaymentNotificationPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.paymentNotificationDetail,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PaymentNotificationDetailPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.paymentError,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return PaymentErrorPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            message: args['message'] as String?,
          );
        },
      ),

      // ── Attendance [PKG-SAMS-006] ──────────────────────────────────
      GoRoute(
        path: RouteNames.generateAttendanceCode,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return GenerateAttendanceCodePage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.attendanceSession,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AttendanceSessionPage(
            lecturerID: args['lecturerID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            subjectID: args['subjectID'] as int? ?? 0,
            subjectName: args['subjectName'] as String? ?? '',
            code: args['code'] as String? ?? '',
            expiryMinutes: args['expiryMinutes'] as int? ?? 15,
          );
        },
      ),
      GoRoute(
        path: RouteNames.attendanceCheckIn,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AttendanceCheckInPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.locationVerification,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return LocationVerificationPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            subjectID: args['subjectID'] as int? ?? 0,
            enteredCode: args['enteredCode'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.confirmAttendance,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ConfirmAttendancePage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            subjectID: args['subjectID'] as int? ?? 0,
            enteredCode: args['enteredCode'] as String? ?? '',
            locationVerified:
                args['locationVerified'] as bool? ?? false,
          );
        },
      ),
      GoRoute(
        path: RouteNames.attendanceSuccess,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AttendanceSuccessPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.attendanceError,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AttendanceErrorPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
            message: args['message'] as String?,
          );
        },
      ),
      GoRoute(
        path: RouteNames.attendanceRecord,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AttendanceRecordPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: RouteNames.attendanceSummary,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return AttendanceSummaryPage(
            userID: args['userID'] as int? ?? 0,
            fullName: args['fullName'] as String? ?? '',
          );
        },
      ),
    ],
  );
}
