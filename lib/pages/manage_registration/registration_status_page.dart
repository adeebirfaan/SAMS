// RegistrationStatusPage [PKG-SAMS-003-004]
// SDD Algorithm:
// 1. DisplayRegistrationStatus() — load student's registration records
// 2. retrieveRegistrationData() — query registrations by studentID
// 3. ShowStatusBadge() — color-coded badge for each status
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/registration_controller.dart';
import '../../models/registration.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class RegistrationStatusPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const RegistrationStatusPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<RegistrationStatusPage> createState() =>
      _RegistrationStatusPageState();
}

class _RegistrationStatusPageState extends State<RegistrationStatusPage> {
  final _controller = RegistrationController();
  bool _loading = true;
  List<Registration> _registrations = [];

  @override
  void initState() {
    super.initState();
    // SDD: retrieveRegistrationData()
    _loadRegistrations();
  }

  Future<void> _loadRegistrations() async {
    try {
      final regs =
          await _controller.getStudentRegistrations(widget.userID);
      if (mounted) {
        setState(() {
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
        title: const Text('Registration Status'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _loadRegistrations();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _registrations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.inbox_outlined,
                          color: AppTheme.textHint, size: 64),
                      const SizedBox(height: 16),
                      const Text('No registrations found.',
                          style: AppTheme.bodySecondary),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: AppTheme.primaryButtonStyle.copyWith(
                          minimumSize: const WidgetStatePropertyAll(
                              Size(200, 48)),
                        ),
                        onPressed: () => context.go(
                          RouteNames.openRegistration,
                          extra: {
                            'userID': widget.userID,
                            'fullName': widget.fullName,
                          },
                        ),
                        child: const Text('Register Subjects'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _registrations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final reg = _registrations[index];
                    return _RegistrationCard(registration: reg);
                  },
                ),
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  final Registration registration;
  const _RegistrationCard({required this.registration});

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved':
        return AppTheme.successGreen;
      case 'Rejected':
        return AppTheme.errorRed;
      default:
        return AppTheme.warningAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor =
        _statusColor(registration.registrationStatus);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subject #${registration.subjectID}',
                  style: AppTheme.heading3),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: statusColor.withAlpha(80)),
                ),
                child: Text(
                  registration.registrationStatus,
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Date: ${_formatDate(registration.registrationDate)}',
            style: AppTheme.caption,
          ),
          if (registration.rejectionReason != null) ...[
            const SizedBox(height: 6),
            Text(
              'Reason: ${registration.rejectionReason}',
              style: const TextStyle(
                  color: AppTheme.errorRed, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';
}
