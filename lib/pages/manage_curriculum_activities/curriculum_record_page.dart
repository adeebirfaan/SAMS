// CurriculumRecordPage [PKG-SAMS-005-005]
// SDD Algorithm:
// 1. DisplayCurriculumRecord() — show student's enrolled activities
// 2. getClaimStatus() — fetch enrollment records with claim info
// 3. MapsToClaimHourRequest() — student submits credit claim
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class CurriculumRecordPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const CurriculumRecordPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<CurriculumRecordPage> createState() => _CurriculumRecordPageState();
}

class _CurriculumRecordPageState extends State<CurriculumRecordPage> {
  final _controller = CurriculumActivityController();
  bool _loading = true;
  List<Map<String, dynamic>> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    try {
      final records = await _controller.getClaimStatus(widget.userID);
      if (mounted) {
        setState(() {
          _records = records;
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
        title: const Text('My Activity Records'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.curriculumActivityList,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _loadRecords();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.inbox_outlined,
                          color: AppTheme.textHint, size: 64),
                      const SizedBox(height: 16),
                      const Text('No enrolled activities.',
                          style: AppTheme.bodySecondary),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: AppTheme.primaryButtonStyle.copyWith(
                          minimumSize: const WidgetStatePropertyAll(
                              Size(200, 48)),
                        ),
                        onPressed: () => context.go(
                          RouteNames.curriculumActivityList,
                          extra: {
                            'userID': widget.userID,
                            'fullName': widget.fullName,
                          },
                        ),
                        child: const Text('Browse Activities'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _records.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final record = _records[index];
                    final claimStatus =
                        record['claimStatus'] as String? ?? 'Not Claimed';
                    final activityID =
                        record['activityID'] as int? ?? 0;
                    final creditHour =
                        record['creditHour'] as int? ?? 0;
                    final canClaim = claimStatus == 'Not Claimed';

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
                              _ClaimBadge(status: claimStatus),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('Credit Hours: $creditHour',
                              style: AppTheme.caption),
                          if (canClaim) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.accentTeal,
                                side: const BorderSide(
                                    color: AppTheme.accentTeal),
                                minimumSize: const Size(double.infinity, 40),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.upload_outlined,
                                  size: 16),
                              label: const Text('Submit Claim'),
                              // SDD: MapsToClaimHourRequest()
                              onPressed: () => context.go(
                                RouteNames.claimHourRequest,
                                extra: {
                                  'activityID': activityID,
                                  'creditHour': creditHour,
                                  'userID': widget.userID,
                                  'fullName': widget.fullName,
                                },
                              ),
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

class _ClaimBadge extends StatelessWidget {
  final String status;
  const _ClaimBadge({required this.status});

  Color get _color {
    switch (status) {
      case 'Approved':
        return AppTheme.successGreen;
      case 'Rejected':
        return AppTheme.errorRed;
      case 'Pending':
        return AppTheme.warningAmber;
      default:
        return AppTheme.textHint;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withAlpha(80)),
      ),
      child: Text(
        status,
        style: TextStyle(
            color: _color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
