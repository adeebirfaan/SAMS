// AttendanceSessionPage [PKG-SAMS-006-001]
// SDD Algorithm:
// 1. DisplaySession() — show generated attendance code prominently
// 2. ShowExpiryCountdown() — display remaining minutes
// 3. MapsToAttendanceRecord() — view records link
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class AttendanceSessionPage extends StatefulWidget {
  final int lecturerID;
  final String fullName;
  final int subjectID;
  final String subjectName;
  final String code;
  final int expiryMinutes;

  const AttendanceSessionPage({
    super.key,
    required this.lecturerID,
    required this.fullName,
    required this.subjectID,
    required this.subjectName,
    required this.code,
    required this.expiryMinutes,
  });

  @override
  State<AttendanceSessionPage> createState() =>
      _AttendanceSessionPageState();
}

class _AttendanceSessionPageState extends State<AttendanceSessionPage> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.expiryMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  bool get _expired => _remainingSeconds == 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Active Session'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.lecturerDashboard,
            extra: {
              'userID': widget.lecturerID,
              'fullName': widget.fullName,
            },
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt_outlined),
            tooltip: 'View Records',
            onPressed: () => context.go(
              RouteNames.attendanceRecord,
              extra: {
                'userID': widget.lecturerID,
                'fullName': widget.fullName,
              },
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.subjectName, style: AppTheme.heading3),
              const SizedBox(height: 32),

              // Code display
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 24),
                decoration: BoxDecoration(
                  color: _expired
                      ? AppTheme.backgroundTertiary
                      : AppTheme.accentTeal.withAlpha(20),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _expired
                        ? AppTheme.borderColor
                        : AppTheme.accentTeal,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  widget.code,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: _expired
                        ? AppTheme.textHint
                        : AppTheme.accentTeal,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Countdown
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    color:
                        _expired ? AppTheme.errorRed : AppTheme.warningAmber,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _expired ? 'Code Expired' : 'Expires in $_formattedTime',
                    style: TextStyle(
                      color: _expired
                          ? AppTheme.errorRed
                          : AppTheme.warningAmber,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              const Text(
                'Share this code with students\nfor attendance check-in.',
                style: AppTheme.bodySecondary,
                textAlign: TextAlign.center,
              ),

              if (_expired) ...[
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  style: AppTheme.primaryButtonStyle,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Generate New Code'),
                  onPressed: () => context.go(
                    RouteNames.generateAttendanceCode,
                    extra: {
                      'userID': widget.lecturerID,
                      'fullName': widget.fullName,
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
