// PaymentNotificationDetailPage [PKG-SAMS-007-006]
// SDD Algorithm:
// 1. DisplayStudentsWithOutstandingFees() — list unpaid/partial students
// 2. getStudentsWithOutstandingFees() — load from tuition_fees collection
// 3. sendPaymentNotification() — notify selected student
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/tuition_fee_controller.dart';
import '../../models/tuition_fee.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PaymentNotificationDetailPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const PaymentNotificationDetailPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<PaymentNotificationDetailPage> createState() =>
      _PaymentNotificationDetailPageState();
}

class _PaymentNotificationDetailPageState
    extends State<PaymentNotificationDetailPage> {
  final _controller = TuitionFeeController();
  bool _loading = true;
  List<TuitionFee> _students = [];
  final Set<int> _sending = {};

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    try {
      final students = await _controller.getStudentsWithOutstandingFees();
      if (mounted) {
        setState(() {
          _students = students;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _notify(TuitionFee fee) async {
    setState(() => _sending.add(fee.studentID));
    try {
      // SDD: sendPaymentNotification()
      await _controller.sendPaymentNotification(
        studentID: fee.studentID,
        outstandingAmount: fee.outstandingAmount,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Reminder sent to Student #${fee.studentID}'),
            backgroundColor: AppTheme.successGreen,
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
    } finally {
      if (mounted) setState(() => _sending.remove(fee.studentID));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Outstanding Students'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.paymentNotification,
            extra: {
              'userID': widget.userID,
              'fullName': widget.fullName,
            },
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _students.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: AppTheme.successGreen, size: 64),
                      SizedBox(height: 16),
                      Text('All students have paid.',
                          style: AppTheme.bodySecondary),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _students.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final fee = _students[index];
                    final isSending = _sending.contains(fee.studentID);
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Student #${fee.studentID}',
                                    style: AppTheme.heading3),
                                Text(
                                  'Outstanding: RM ${fee.outstandingAmount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      color: AppTheme.errorRed,
                                      fontSize: 13),
                                ),
                                Text('Status: ${fee.paymentStatus}',
                                    style: AppTheme.caption),
                              ],
                            ),
                          ),
                          isSending
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.accentTeal),
                                )
                              : IconButton(
                                  icon: const Icon(Icons.send_outlined,
                                      color: AppTheme.accentTeal),
                                  tooltip: 'Send Reminder',
                                  onPressed: () => _notify(fee),
                                ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
