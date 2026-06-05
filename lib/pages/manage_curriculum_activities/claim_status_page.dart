// ClaimStatusPage [PKG-SAMS-005-006]
// SDD Algorithm:
// 1. DisplayClaimStatus() — show all enrollment records with claim status
// 2. getClaimStatus() — fetch from curriculum_enrollments by studentID
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ClaimStatusPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const ClaimStatusPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<ClaimStatusPage> createState() => _ClaimStatusPageState();
}

class _ClaimStatusPageState extends State<ClaimStatusPage> {
  final _controller = CurriculumActivityController();
  bool _loading = true;
  List<Map<String, dynamic>> _claims = [];

  @override
  void initState() {
    super.initState();
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    try {
      final claims = await _controller.getClaimStatus(widget.userID);
      if (mounted) {
        setState(() {
          _claims = claims
              .where((c) => c['claimStatus'] != 'Not Claimed')
              .toList();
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
        title: const Text('Claim Status'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.curriculumRecord,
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
                      Icon(Icons.inbox_outlined,
                          color: AppTheme.textHint, size: 64),
                      SizedBox(height: 16),
                      Text('No claims submitted yet.',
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
                    final status =
                        claim['claimStatus'] as String? ?? 'Pending';
                    final activityID =
                        claim['activityID'] as int? ?? 0;
                    final credited =
                        claim['claimedCreditHour'] as int? ?? 0;
                    final rejected =
                        claim['rejectionReason'] as String?;

                    Color statusColor;
                    switch (status) {
                      case 'Approved':
                        statusColor = AppTheme.successGreen;
                        break;
                      case 'Rejected':
                        statusColor = AppTheme.errorRed;
                        break;
                      default:
                        statusColor = AppTheme.warningAmber;
                    }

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
                              Text('Activity #$activityID',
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
                                  status,
                                  style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Claimed: $credited credit hour(s)',
                            style: AppTheme.bodySecondary,
                          ),
                          if (rejected != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Reason: $rejected',
                              style: const TextStyle(
                                  color: AppTheme.errorRed, fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
