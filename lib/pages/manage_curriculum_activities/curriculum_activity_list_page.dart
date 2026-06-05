// CurriculumActivityListPage [PKG-SAMS-005-001]
// SDD Algorithm:
// 1. DisplayActivityList() — load all curriculum activities from Firestore
// 2. getAllActivities() — fetch activity list
// 3. MapsToActivityDetail() — tap activity → activityDetail page
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/curriculum_activity_controller.dart';
import '../../models/curriculum_activity.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class CurriculumActivityListPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const CurriculumActivityListPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<CurriculumActivityListPage> createState() =>
      _CurriculumActivityListPageState();
}

class _CurriculumActivityListPageState
    extends State<CurriculumActivityListPage> {
  final _controller = CurriculumActivityController();
  bool _loading = true;
  List<CurriculumActivity> _activities = [];

  @override
  void initState() {
    super.initState();
    // SDD: DisplayActivityList() via getAllActivities()
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    try {
      final activities = await _controller.getAllActivities();
      if (mounted) {
        setState(() {
          _activities = activities;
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
        title: const Text('Curriculum Activities'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.track_changes_outlined),
            tooltip: 'My Progress',
            onPressed: () => context.go(
              RouteNames.curriculumProgress,
              extra: {
                'userID': widget.userID,
                'fullName': widget.fullName,
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.folder_outlined),
            tooltip: 'My Records',
            onPressed: () => context.go(
              RouteNames.curriculumRecord,
              extra: {
                'userID': widget.userID,
                'fullName': widget.fullName,
              },
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _activities.isEmpty
              ? const Center(
                  child: Text('No activities available.',
                      style: AppTheme.bodySecondary))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _activities.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final activity = _activities[index];
                    return _ActivityCard(
                      activity: activity,
                      onTap: () => context.go(
                        // SDD: MapsToActivityDetail()
                        RouteNames.activityDetail,
                        extra: {
                          'activityID': activity.activityID,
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

class _ActivityCard extends StatelessWidget {
  final CurriculumActivity activity;
  final VoidCallback onTap;

  const _ActivityCard({required this.activity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final spotsLeft = activity.maxCapacity - activity.currentCapacity;
    final isFull = activity.isFull;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(activity.activityName,
                        style: AppTheme.heading3),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isFull
                          ? AppTheme.errorRed.withAlpha(30)
                          : AppTheme.accentTeal.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isFull ? 'Full' : '$spotsLeft slots left',
                      style: TextStyle(
                        color: isFull
                            ? AppTheme.errorRed
                            : AppTheme.accentTeal,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      color: AppTheme.textHint, size: 14),
                  const SizedBox(width: 4),
                  Text(activity.venue, style: AppTheme.caption),
                  const SizedBox(width: 12),
                  const Icon(Icons.access_time,
                      color: AppTheme.textHint, size: 14),
                  const SizedBox(width: 4),
                  Text(activity.activityTime, style: AppTheme.caption),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.star_outline,
                      color: AppTheme.accentTeal, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${activity.creditHour} credit hour(s)',
                    style: AppTheme.caption
                        .copyWith(color: AppTheme.accentTeal),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
