// RejectRegistrationPage [PKG-SAMS-003-006]
// SDD Algorithm:
// 1. DisplayRejectionForm() — text field for rejection reason
// 2. captureRejectionReason() — validate non-empty reason
// 3. rejectRegistration() — call controller then navigate back
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/registration_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class RejectRegistrationPage extends StatefulWidget {
  final int registrationID;
  final int studentID;
  final int registrarID;
  final int userID;
  final String fullName;

  const RejectRegistrationPage({
    super.key,
    required this.registrationID,
    required this.studentID,
    required this.registrarID,
    required this.userID,
    required this.fullName,
  });

  @override
  State<RejectRegistrationPage> createState() =>
      _RejectRegistrationPageState();
}

class _RejectRegistrationPageState extends State<RejectRegistrationPage> {
  final _controller = RegistrationController();
  final _reasonCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _reject() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      // SDD: rejectRegistration()
      await _controller.rejectRegistration(
        registrationID: widget.registrationID,
        registrarID: widget.registrarID,
        rejectionReason: _reasonCtrl.text.trim(),
      );
      if (mounted) {
        context.go(
          RouteNames.pendingRegistration,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      }
    } catch (e) {
      setState(() => _submitting = false);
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
        title: const Text('Reject Registration'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _submitting
              ? null
              : () => context.go(
                    RouteNames.pendingRegistration,
                    extra: {
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                    },
                  ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.cancel_outlined,
                  color: AppTheme.errorRed, size: 48),
              const SizedBox(height: 16),
              const Text('Reject Registration', style: AppTheme.heading2),
              const SizedBox(height: 8),
              Text(
                'Student #${widget.studentID} — Registration #${widget.registrationID}',
                style: AppTheme.bodySecondary,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _reasonCtrl,
                style: AppTheme.bodyPrimary,
                decoration: AppTheme.inputDecoration(
                  'Rejection Reason',
                  hint: 'Enter the reason for rejecting this registration',
                ),
                maxLines: 4,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Rejection reason is required'
                    : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorRed,
                  foregroundColor: AppTheme.textPrimary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _submitting ? null : _reject,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.backgroundPrimary)),
                      )
                    : const Text('Confirm Rejection'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: AppTheme.secondaryButtonStyle,
                onPressed: _submitting
                    ? null
                    : () => context.go(
                          RouteNames.pendingRegistration,
                          extra: {
                            'userID': widget.userID,
                            'fullName': widget.fullName,
                          },
                        ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
