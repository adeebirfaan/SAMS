// AttendanceSummaryPage [PKG-SAMS-006-008]
// SDD Algorithm:
// 1. DisplayAttendanceSummary() — show attendance count grouped by subject
// 2. displayAttendanceSummary() — call controller.getAttendanceSummary()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/attendance_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AttendanceSummaryPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const AttendanceSummaryPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<AttendanceSummaryPage> createState() =>
      _AttendanceSummaryPageState();
}

class _AttendanceSummaryPageState extends State<AttendanceSummaryPage> {
  final _controller = AttendanceController();
  bool _loading = true;
  Map<int, int> _summary = {};

  @override
  void initState() {
    super.initState();
    // SDD: displayAttendanceSummary()
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    try {
      final summary =
          await _controller.getAttendanceSummary(widget.userID);
      if (mounted) {
        setState(() {
          _summary = summary;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSessions =
        _summary.values.fold<int>(0, (sum, v) => sum + v);

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Attendance Summary'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.attendanceRecord,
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
                  // Total banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.accentTeal, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bar_chart_outlined,
                            color: AppTheme.accentTeal, size: 32),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalSessions Total Sessions',
                              style: AppTheme.heading3,
                            ),
                            Text(
                              'Across ${_summary.length} subject(s)',
                              style: AppTheme.bodySecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('By Subject', style: AppTheme.heading3),
                  const SizedBox(height: 12),

                  if (_summary.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 32),
                        child: Text('No attendance data yet.',
                            style: AppTheme.bodySecondary),
                      ),
                    )
                  else
                    ..._summary.entries.map(
                      (entry) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundSecondary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.borderColor, width: 0.5),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Subject #${entry.key}',
                                    style: AppTheme.heading3),
                                const Text('Sessions attended',
                                    style: AppTheme.caption),
                              ],
                            ),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppTheme.accentTeal.withAlpha(25),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${entry.value}',
                                  style: AppTheme.heading2
                                      .copyWith(color: AppTheme.accentTeal),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
