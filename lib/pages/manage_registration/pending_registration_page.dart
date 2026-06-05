// PendingRegistrationPage [PKG-SAMS-003-005]
// SDD Algorithm:
// 1. DisplayPendingRegistration() — load all Pending registrations
// 2. approveRegistration() — Faculty Registrar approves
// 3. rejectRegistration() → rejectRegistration page
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/registration_controller.dart';
import '../../models/registration.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PendingRegistrationPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const PendingRegistrationPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<PendingRegistrationPage> createState() =>
      _PendingRegistrationPageState();
}

class _PendingRegistrationPageState extends State<PendingRegistrationPage> {
  final _controller = RegistrationController();
  bool _loading = true;
  List<Registration> _pending = [];

  @override
  void initState() {
    super.initState();
    // SDD: DisplayPendingRegistration()
    _loadPending();
  }

  Future<void> _loadPending() async {
    try {
      final regs = await _controller.getPendingRegistrations();
      if (mounted) {
        setState(() {
          _pending = regs;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve(Registration reg) async {
    try {
      // SDD: approveRegistration()
      await _controller.approveRegistration(
        registrationID: reg.registrationID,
        registrarID: widget.userID,
      );
      setState(() => _pending.remove(reg));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration approved.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Pending Registrations'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.facultyRegistrarDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _loadPending();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _pending.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: AppTheme.successGreen, size: 64),
                      SizedBox(height: 16),
                      Text('No pending registrations.',
                          style: AppTheme.bodySecondary),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pending.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final reg = _pending[index];
                    return _PendingCard(
                      registration: reg,
                      onApprove: () => _approve(reg),
                      onReject: () => context.go(
                        RouteNames.rejectRegistration,
                        extra: {
                          'registrationID': reg.registrationID,
                          'studentID': reg.userID,
                          'registrarID': widget.userID,
                          'userID': widget.userID,
                          'fullName': widget.fullName,
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  final Registration registration;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingCard({
    required this.registration,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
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
              Text('Student #${registration.userID}',
                  style: AppTheme.heading3),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.warningAmber.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: AppTheme.warningAmber.withAlpha(80)),
                ),
                child: const Text(
                  'Pending',
                  style: TextStyle(
                      color: AppTheme.warningAmber,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Subject ID: ${registration.subjectID}',
              style: AppTheme.bodySecondary),
          Text(
            'Submitted: ${_formatDate(registration.registrationDate)}',
            style: AppTheme.caption,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successGreen,
                    foregroundColor: AppTheme.textPrimary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: onApprove,
                  child: const Text('Approve'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorRed,
                    side: const BorderSide(color: AppTheme.errorRed),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: onReject,
                  child: const Text('Reject'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';
}
