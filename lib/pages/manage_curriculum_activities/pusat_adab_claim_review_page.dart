// PusatAdabClaimReviewPage [PKG-SAMS-005-007]
// SDD Algorithm:
// 1. DisplayPendingClaims() — load all Pending enrollment claims
// 2. reviewClaim() — Approve or Reject with optional reason
// 3. getPendingClaims() — query curriculum_enrollments where claimStatus=Pending
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PusatAdabClaimReviewPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const PusatAdabClaimReviewPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<PusatAdabClaimReviewPage> createState() =>
      _PusatAdabClaimReviewPageState();
}

class _PusatAdabClaimReviewPageState
    extends State<PusatAdabClaimReviewPage> {
  final _controller = CurriculumActivityController();
  bool _loading = true;
  List<Map<String, dynamic>> _claims = [];

  @override
  void initState() {
    super.initState();
    // SDD: getPendingClaims()
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    try {
      final claims = await _controller.getPendingClaims();
      if (mounted) {
        setState(() {
          _claims = claims;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _review(Map<String, dynamic> claim, String decision) async {
    final studentID = claim['studentID'] as int? ?? 0;
    final activityID = claim['activityID'] as int? ?? 0;

    String? rejectionReason;
    if (decision == 'Rejected') {
      rejectionReason = await _showRejectionDialog();
      if (rejectionReason == null) return; // user cancelled
    }

    try {
      // SDD: reviewClaim()
      await _controller.reviewClaim(
        studentID: studentID,
        activityID: activityID,
        reviewerID: widget.userID,
        decision: decision,
        rejectionReason: rejectionReason,
      );
      setState(() => _claims.remove(claim));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Claim $decision successfully.'),
            backgroundColor: decision == 'Approved'
                ? AppTheme.successGreen
                : AppTheme.errorRed,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<String?> _showRejectionDialog() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.backgroundSecondary,
        title: const Text('Rejection Reason', style: AppTheme.heading3),
        content: TextField(
          controller: ctrl,
          style: AppTheme.bodyPrimary,
          decoration: AppTheme.inputDecoration('Reason'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Review Claims'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.pusatAdabDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _loadClaims();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _claims.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: AppTheme.successGreen, size: 64),
                      SizedBox(height: 16),
                      Text('No pending claims.',
                          style: AppTheme.bodySecondary),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _claims.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final claim = _claims[index];
                    final studentID = claim['studentID'] as int? ?? 0;
                    final activityID = claim['activityID'] as int? ?? 0;
                    final credited =
                        claim['claimedCreditHour'] as int? ?? 0;

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.borderColor, width: 0.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Student #$studentID',
                                  style: AppTheme.heading3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.warningAmber.withAlpha(30),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text('Pending',
                                    style: TextStyle(
                                        color: AppTheme.warningAmber,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Activity #$activityID',
                              style: AppTheme.bodySecondary),
                          Text('Claimed: $credited credit hour(s)',
                              style: AppTheme.caption),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.successGreen,
                                    foregroundColor: AppTheme.textPrimary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                  ),
                                  onPressed: () =>
                                      _review(claim, 'Approved'),
                                  child: const Text('Approve'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.errorRed,
                                    side: const BorderSide(
                                        color: AppTheme.errorRed),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                  ),
                                  onPressed: () =>
                                      _review(claim, 'Rejected'),
                                  child: const Text('Reject'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
