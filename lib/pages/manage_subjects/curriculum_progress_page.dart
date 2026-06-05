// CurriculumProgressPage [PKG-SAMS-004-006]
// SDD Algorithm:
// 1. DisplayCurriculumProgress() — show completed vs required credit hours
// 2. retrieveCurriculumProgress() — call subjectController
// 3. ShowProgressBar() — visual credit hour completion indicator
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/subject_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class CurriculumProgressPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const CurriculumProgressPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<CurriculumProgressPage> createState() =>
      _CurriculumProgressPageState();
}

class _CurriculumProgressPageState extends State<CurriculumProgressPage> {
  final _controller = SubjectController();
  bool _loading = true;
  int _completed = 0;
  int _required = 8;

  @override
  void initState() {
    super.initState();
    // SDD: retrieveCurriculumProgress()
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final progress =
          await _controller.getCurriculumProgress(widget.userID);
      if (mounted) {
        setState(() {
          _completed = progress['completed'] ?? 0;
          _required = progress['required'] ?? 8;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _required > 0 ? (_completed / _required).clamp(0.0, 1.0) : 0.0;
    final percentage = (progress * 100).toInt();
    final remaining = (_required - _completed).clamp(0, _required);
    final isDone = _completed >= _required;

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Curriculum Progress'),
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
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Circular progress indicator
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 12,
                            backgroundColor:
                                AppTheme.backgroundTertiary,
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                                    AppTheme.accentTeal),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$percentage%',
                              style: AppTheme.heading1
                                  .copyWith(fontSize: 32),
                            ),
                            const Text('Complete',
                                style: AppTheme.caption),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Status banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppTheme.successGreen.withAlpha(20)
                          : AppTheme.backgroundSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDone
                            ? AppTheme.successGreen
                            : AppTheme.borderColor,
                        width: isDone ? 1.0 : 0.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        if (isDone)
                          const Icon(Icons.check_circle_outline,
                              color: AppTheme.successGreen, size: 32),
                        Text(
                          isDone
                              ? 'Curriculum Requirement Fulfilled!'
                              : 'In Progress',
                          style: AppTheme.heading3.copyWith(
                              color: isDone
                                  ? AppTheme.successGreen
                                  : AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 16),
                        _ProgressRow('Completed',
                            '$_completed credit hours',
                            color: AppTheme.accentTeal),
                        const SizedBox(height: 8),
                        _ProgressRow(
                            'Required', '$_required credit hours'),
                        const SizedBox(height: 8),
                        _ProgressRow('Remaining',
                            '$remaining credit hours',
                            color: remaining > 0
                                ? AppTheme.warningAmber
                                : AppTheme.successGreen),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  OutlinedButton.icon(
                    style: AppTheme.secondaryButtonStyle,
                    icon: const Icon(Icons.event_available_outlined),
                    label: const Text('View Activities'),
                    onPressed: () => context.go(
                      RouteNames.curriculumActivityList,
                      extra: {
                        'userID': widget.userID,
                        'fullName': widget.fullName,
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _ProgressRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.bodySecondary),
        Text(
          value,
          style: AppTheme.bodyPrimary.copyWith(
            color: color ?? AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
