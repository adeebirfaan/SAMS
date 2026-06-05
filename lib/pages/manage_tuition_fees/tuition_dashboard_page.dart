// TuitionDashboardPage [PKG-SAMS-007-001]
// SDD Algorithm:
// 1. DisplayPaymentStatus() — load tuition fee record for student
// 2. retrievePaymentStatus() — call getTuitionFeeStatus()
// 3. ShowPaymentSummary() — display total, paid, outstanding
// 4. MapsToPaymentForm() — student taps Pay button
// 5. MapsToPaymentHistory() — view past transactions
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/tuition_fee_controller.dart';
import '../../models/tuition_fee.dart';
import '../../core/constants/app_theme.dart';
import '../../core/widgets/bottom_navigation_bar.dart';
import '../../core/constants/app_constants.dart';
import '../../routes/route_names.dart';

class TuitionDashboardPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const TuitionDashboardPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<TuitionDashboardPage> createState() => _TuitionDashboardPageState();
}

class _TuitionDashboardPageState extends State<TuitionDashboardPage> {
  final _controller = TuitionFeeController();
  bool _loading = true;
  TuitionFee? _fee;

  @override
  void initState() {
    super.initState();
    // SDD: retrievePaymentStatus()
    _loadFee();
  }

  Future<void> _loadFee() async {
    try {
      final fee = await _controller.getTuitionFeeStatus(widget.userID);
      if (mounted) {
        setState(() {
          _fee = fee;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Paid':
        return AppTheme.successGreen;
      case 'Partial':
        return AppTheme.warningAmber;
      default:
        return AppTheme.errorRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Tuition Fees'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.studentDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _fee == null
              ? const Center(
                  child: Text('No tuition fee record found.',
                      style: AppTheme.bodySecondary))
              : _buildBody(_fee!),
      bottomNavigationBar: SAMSBottomNavigationBar(
        userRole: AppConstants.roleStudent,
        currentIndex: 0,
        userID: widget.userID,
        fullName: widget.fullName,
      ),
    );
  }

  Widget _buildBody(TuitionFee fee) {
    final statusColor = _statusColor(fee.paymentStatus);
    final isPaid = fee.paymentStatus == 'Paid';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: statusColor.withAlpha(80), width: 1),
            ),
            child: Column(
              children: [
                Icon(
                  isPaid
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_outlined,
                  color: statusColor,
                  size: 40,
                ),
                const SizedBox(height: 8),
                Text(
                  fee.paymentStatus,
                  style: AppTheme.heading2.copyWith(color: statusColor),
                ),
                if (!isPaid)
                  Text(
                    'RM ${fee.outstandingAmount.toStringAsFixed(2)} outstanding',
                    style: AppTheme.bodySecondary,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Payment details card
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
                const Text('Fee Summary', style: AppTheme.heading3),
                const SizedBox(height: 16),
                _FeeRow('Total Amount',
                    'RM ${fee.totalAmount.toStringAsFixed(2)}'),
                const Divider(color: AppTheme.borderColor),
                _FeeRow('Amount Paid',
                    'RM ${fee.paidAmount.toStringAsFixed(2)}',
                    color: AppTheme.successGreen),
                const SizedBox(height: 4),
                _FeeRow(
                  'Outstanding',
                  'RM ${fee.outstandingAmount.toStringAsFixed(2)}',
                  color: fee.outstandingAmount > 0
                      ? AppTheme.errorRed
                      : AppTheme.successGreen,
                ),
                if (fee.paymentDate != null) ...[
                  const SizedBox(height: 8),
                  _FeeRow(
                    'Last Payment',
                    '${fee.paymentDate!.day}/${fee.paymentDate!.month}/'
                        '${fee.paymentDate!.year}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Actions
          if (!isPaid)
            ElevatedButton.icon(
              style: AppTheme.primaryButtonStyle,
              icon: const Icon(Icons.payment_outlined),
              label: const Text('Make Payment'),
              // SDD: MapsToPaymentForm()
              onPressed: () => context.go(
                RouteNames.paymentForm,
                extra: {
                  'userID': widget.userID,
                  'fullName': widget.fullName,
                  'outstandingAmount': fee.outstandingAmount,
                },
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: AppTheme.secondaryButtonStyle,
            icon: const Icon(Icons.history_outlined),
            label: const Text('Payment History'),
            // SDD: MapsToPaymentHistory()
            onPressed: () => context.go(
              RouteNames.paymentHistory,
              extra: {
                'userID': widget.userID,
                'fullName': widget.fullName,
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _FeeRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
      ),
    );
  }
}
