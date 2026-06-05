// OpenRegistrationPage [PKG-SAMS-003-001]
// SDD Algorithm:
// 1. DisplayOpenRegistration() — show semester calendar info
// 2. retrieveCalendarData() — fetch registration open/close dates
// 3. IF registration open: EnableRegistration() → subjectSelection
// 4. ELSE: DisplayClosedBanner()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/registration_controller.dart';
import '../../core/middleware/university_calendar_api.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class OpenRegistrationPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const OpenRegistrationPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<OpenRegistrationPage> createState() => _OpenRegistrationPageState();
}

class _OpenRegistrationPageState extends State<OpenRegistrationPage> {
  final _calendar = UniversityCalendarAPI();
  final _controller = RegistrationController();

  bool _loading = true;
  bool _isOpen = false;
  int _currentWeek = 0;
  List<dynamic> _registrations = [];

  @override
  void initState() {
    super.initState();
    // SDD: retrieveCalendarData() + displayRegistrationStatus()
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final week = await _calendar.getCurrentAcademicWeek();
      final open = await _calendar.isRegistrationPeriodOpen();
      final regs = await _controller.getStudentRegistrations(widget.userID);
      if (mounted) {
        setState(() {
          _currentWeek = week;
          _isOpen = open;
          _registrations = regs;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Open Registration'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Semester status card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Semester Status', style: AppTheme.heading3),
                        const SizedBox(height: 12),
                        _InfoRow('Current Week', 'Week $_currentWeek'),
                        const SizedBox(height: 8),
                        _InfoRow(
                          'Registration',
                          _isOpen ? 'Open' : 'Closed',
                          valueColor: _isOpen
                              ? AppTheme.successGreen
                              : AppTheme.errorRed,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Registration count summary
                  if (_registrations.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('My Registrations',
                              style: AppTheme.heading3),
                          const SizedBox(height: 8),
                          Text(
                            '${_registrations.length} subject(s) registered this semester',
                            style: AppTheme.bodySecondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Closed banner
                  if (!_isOpen)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.errorRed.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.errorRed.withAlpha(80)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline,
                              color: AppTheme.errorRed, size: 20),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Registration period is currently closed. '
                              'Please check back during the registration window.',
                              style: TextStyle(
                                  color: AppTheme.errorRed, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 32),

                  // SDD: EnableRegistration() — start subject selection
                  ElevatedButton.icon(
                    style: _isOpen
                        ? AppTheme.primaryButtonStyle
                        : AppTheme.primaryButtonStyle.copyWith(
                            backgroundColor: WidgetStateProperty.all(
                                AppTheme.backgroundTertiary),
                          ),
                    icon: const Icon(Icons.app_registration_outlined),
                    label: const Text('Start Subject Registration'),
                    onPressed: _isOpen
                        ? () => context.go(
                              RouteNames.subjectSelection,
                              extra: {
                                'userID': widget.userID,
                                'fullName': widget.fullName,
                              },
                            )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: AppTheme.secondaryButtonStyle,
                    icon: const Icon(Icons.list_alt_outlined),
                    label: const Text('View Registration Status'),
                    onPressed: () => context.go(
                      RouteNames.registrationStatus,
                      extra: {
                        'userID': widget.userID,
                        'fullName': widget.fullName,
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.bodySecondary),
        Text(
          value,
          style: AppTheme.bodyPrimary.copyWith(
            color: valueColor ?? AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
