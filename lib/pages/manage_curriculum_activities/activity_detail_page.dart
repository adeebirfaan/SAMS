// ActivityDetailPage [PKG-SAMS-005-002]
// SDD Algorithm:
// 1. DisplayActivityDetail() — load activity by ID
// 2. IF full: MapsToActivityFullError()
// 3. IF not full: MapsToJoinActivity() on button tap
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../models/curriculum_activity.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ActivityDetailPage extends StatefulWidget {
  final int activityID;
  final int userID;
  final String fullName;

  const ActivityDetailPage({
    super.key,
    required this.activityID,
    required this.userID,
    required this.fullName,
  });

  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> {
  final _controller = CurriculumActivityController();
  bool _loading = true;
  CurriculumActivity? _activity;

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    try {
      final all = await _controller.getAllActivities();
      final match = all.where((a) => a.activityID == widget.activityID);
      if (mounted) {
        setState(() {
          _activity = match.isNotEmpty ? match.first : null;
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
        title: const Text('Activity Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.curriculumActivityList,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _activity == null
              ? const Center(
                  child: Text('Activity not found.',
                      style: AppTheme.bodySecondary))
              : _buildDetail(_activity!),
    );
  }

  Widget _buildDetail(CurriculumActivity activity) {
    final spotsLeft = activity.maxCapacity - activity.currentCapacity;
    final date = activity.activityDate;
    final dateStr = '${date.day}/${date.month}/${date.year}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(activity.activityName, style: AppTheme.heading1),
          const SizedBox(height: 16),
          _DetailRow(Icons.calendar_today_outlined, 'Date', dateStr),
          _DetailRow(Icons.access_time, 'Time', activity.activityTime),
          _DetailRow(Icons.location_on_outlined, 'Venue', activity.venue),
          _DetailRow(Icons.people_outline, 'Slots',
              '${activity.currentCapacity}/${activity.maxCapacity} enrolled'),
          _DetailRow(Icons.star_outline, 'Credit Hours',
              '${activity.creditHour} hour(s)'),
          const SizedBox(height: 20),
          const Text('Description', style: AppTheme.heading3),
          const SizedBox(height: 8),
          Text(activity.description, style: AppTheme.bodySecondary),
          const SizedBox(height: 32),

          // Slot availability badge
          if (activity.isFull)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppTheme.errorRed.withAlpha(60)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.block, color: AppTheme.errorRed, size: 20),
                  SizedBox(width: 12),
                  Text('This activity is full',
                      style: TextStyle(color: AppTheme.errorRed)),
                ],
              ),
            )
          else
            Column(
              children: [
                Text(
                  '$spotsLeft spot(s) remaining',
                  style: AppTheme.bodySecondary,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: AppTheme.primaryButtonStyle,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Join Activity'),
                  // SDD: MapsToJoinActivity()
                  onPressed: () => context.go(
                    RouteNames.joinActivity,
                    extra: {
                      'activityID': activity.activityID,
                      'activity': activity.toMap(),
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accentTeal, size: 18),
          const SizedBox(width: 12),
          Text('$label: ', style: AppTheme.bodySecondary),
          Expanded(
            child: Text(value,
                style: AppTheme.bodyPrimary
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
