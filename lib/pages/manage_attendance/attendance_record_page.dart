// AttendanceRecordPage [PKG-SAMS-006-007]
// SDD Algorithm:
// 1. DisplayAttendanceRecord() — load attendance records for user
// 2. displayAttendanceRecord() — query by studentID
// 3. ShowAttendanceList() — render list with date, subject, status
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/attendance_controller.dart';
import '../../models/attendance.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AttendanceRecordPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const AttendanceRecordPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<AttendanceRecordPage> createState() =>
      _AttendanceRecordPageState();
}

class _AttendanceRecordPageState extends State<AttendanceRecordPage> {
  final _controller = AttendanceController();
  bool _loading = true;
  List<Attendance> _records = [];

  @override
  void initState() {
    super.initState();
    // SDD: displayAttendanceRecord()
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    try {
      final records =
          await _controller.getAttendanceRecords(widget.userID);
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
        title: const Text('Attendance Records'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            tooltip: 'Summary',
            onPressed: () => context.go(
              RouteNames.attendanceSummary,
              extra: {
                'userID': widget.userID,
                'fullName': widget.fullName,
              },
            ),
          ),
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
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy_outlined,
                          color: AppTheme.textHint, size: 64),
                      SizedBox(height: 16),
                      Text('No attendance records found.',
                          style: AppTheme.bodySecondary),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _records.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final record = _records[index];
                    final date = record.attendanceDateTime;
                    final dateStr =
                        '${date.day}/${date.month}/${date.year}  '
                        '${date.hour.toString().padLeft(2, '0')}:'
                        '${date.minute.toString().padLeft(2, '0')}';

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.borderColor, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.how_to_reg_outlined,
                                color: AppTheme.successGreen, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Subject #${record.subjectID}',
                                  style: AppTheme.heading3,
                                ),
                                Text(dateStr, style: AppTheme.caption),
                                Text(
                                    'Location: ${record.gpsLocation}',
                                    style: AppTheme.caption),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withAlpha(30),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              record.attendanceStatus,
                              style: const TextStyle(
                                  color: AppTheme.successGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
