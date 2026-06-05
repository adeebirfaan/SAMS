// JoinActivityPage [PKG-SAMS-005-003]
// SDD Algorithm:
// 1. DisplayJoinConfirmation() — show activity summary before enrolling
// 2. joinActivity() — call controller; handle errors
// 3. IF max_activities_reached → fullCreditError
// 4. IF activity_full → activityFullError
// 5. IF success → curriculumRecord
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../models/curriculum_activity.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class JoinActivityPage extends StatefulWidget {
  final int activityID;
  final CurriculumActivity activity;
  final int userID;
  final String fullName;

  const JoinActivityPage({
    super.key,
    required this.activityID,
    required this.activity,
    required this.userID,
    required this.fullName,
  });

  @override
  State<JoinActivityPage> createState() => _JoinActivityPageState();
}

class _JoinActivityPageState extends State<JoinActivityPage> {
  final _controller = CurriculumActivityController();
  bool _joining = false;

  Future<void> _join() async {
    setState(() => _joining = true);
    try {
      // SDD: joinActivity()
      await _controller.joinActivity(
        studentID: widget.userID,
        activityID: widget.activityID,
      );
      if (mounted) {
        context.go(
          RouteNames.curriculumRecord,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      }
    } catch (e) {
      setState(() => _joining = false);
      final msg = e.toString().replaceAll('Exception: ', '');
      if (!mounted) return;
      if (msg.contains('max_activities')) {
        // SDD: MapsToFullCreditError()
        context.go(
          RouteNames.fullCreditError,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      } else if (msg.contains('activity_full')) {
        // SDD: MapsToActivityFullError()
        context.go(
          RouteNames.activityFullError,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $msg'),
              backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final date = activity.activityDate;
    final dateStr = '${date.day}/${date.month}/${date.year}';

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Join Activity'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _joining
              ? null
              : () => context.go(
                    RouteNames.activityDetail,
                    extra: {
                      'activityID': widget.activityID,
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                    },
                  ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Confirm Enrollment', style: AppTheme.heading2),
            const SizedBox(height: 4),
            const Text(
              'You are about to join this activity.',
              style: AppTheme.bodySecondary,
            ),
            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.activityName, style: AppTheme.heading3),
                  const SizedBox(height: 12),
                  _Row(Icons.calendar_today_outlined, dateStr),
                  _Row(Icons.access_time, activity.activityTime),
                  _Row(Icons.location_on_outlined, activity.venue),
                  _Row(Icons.star_outline,
                      '${activity.creditHour} credit hour(s)'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              style: AppTheme.primaryButtonStyle,
              onPressed: _joining ? null : _join,
              child: _joining
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.backgroundPrimary)),
                    )
                  : const Text('Confirm & Join'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: AppTheme.secondaryButtonStyle,
              onPressed: _joining
                  ? null
                  : () => context.go(
                        RouteNames.activityDetail,
                        extra: {
                          'activityID': widget.activityID,
                          'userID': widget.userID,
                          'fullName': widget.fullName,
                        },
                      ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Row(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textHint, size: 16),
          const SizedBox(width: 8),
          Text(text, style: AppTheme.bodySecondary),
        ],
      ),
    );
  }
}
