// ClaimHourRequestPage [PKG-SAMS-005-004]
// SDD Algorithm:
// 1. DisplayClaimForm() — show credit hours field pre-filled from activity
// 2. captureClaimDetails() — student enters hours claimed
// 3. submitClaim() — call controller; route on success
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ClaimHourRequestPage extends StatefulWidget {
  final int activityID;
  final int creditHour;
  final int userID;
  final String fullName;

  const ClaimHourRequestPage({
    super.key,
    required this.activityID,
    required this.creditHour,
    required this.userID,
    required this.fullName,
  });

  @override
  State<ClaimHourRequestPage> createState() =>
      _ClaimHourRequestPageState();
}

class _ClaimHourRequestPageState extends State<ClaimHourRequestPage> {
  final _controller = CurriculumActivityController();
  late final TextEditingController _hoursCtrl;
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _hoursCtrl =
        TextEditingController(text: widget.creditHour.toString());
  }

  @override
  void dispose() {
    _hoursCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final hours = int.tryParse(_hoursCtrl.text.trim()) ?? 0;
    setState(() => _submitting = true);
    try {
      // SDD: submitClaim()
      await _controller.submitClaim(
        studentID: widget.userID,
        activityID: widget.activityID,
        claimedCreditHour: hours,
      );
      if (mounted) {
        context.go(
          RouteNames.claimStatus,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      }
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Submit Credit Claim'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _submitting
              ? null
              : () => context.go(
                    RouteNames.curriculumRecord,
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
              const Icon(Icons.upload_file_outlined,
                  color: AppTheme.accentTeal, size: 48),
              const SizedBox(height: 16),
              const Text('Credit Hour Claim', style: AppTheme.heading2),
              const SizedBox(height: 8),
              Text(
                'Activity #${widget.activityID}  ·  '
                'Max: ${widget.creditHour} credit hour(s)',
                style: AppTheme.bodySecondary,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _hoursCtrl,
                style: AppTheme.bodyPrimary,
                keyboardType: TextInputType.number,
                decoration: AppTheme.inputDecoration(
                  'Credit Hours Claimed',
                  hint: 'Enter number of credit hours',
                ),
                validator: (v) {
                  final parsed = int.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid number of hours';
                  }
                  if (parsed > widget.creditHour) {
                    return 'Cannot exceed ${widget.creditHour} hours';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: AppTheme.primaryButtonStyle,
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.backgroundPrimary)),
                      )
                    : const Text('Submit Claim'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
