// ConfirmPaymentPage [PKG-SAMS-007-003]
// SDD Algorithm:
// 1. DisplayConfirmation() — show payment summary
// 2. processPayment() — call controller; record transaction
// 3. IF success: back to tuitionDashboard
// 4. IF error: MapsToPaymentError()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/tuition_fee_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class ConfirmPaymentPage extends StatefulWidget {
  final int userID;
  final String fullName;
  final double amount;
  final String paymentMethod;
  final String referenceNumber;

  const ConfirmPaymentPage({
    super.key,
    required this.userID,
    required this.fullName,
    required this.amount,
    required this.paymentMethod,
    required this.referenceNumber,
  });

  @override
  State<ConfirmPaymentPage> createState() => _ConfirmPaymentPageState();
}

class _ConfirmPaymentPageState extends State<ConfirmPaymentPage> {
  final _controller = TuitionFeeController();
  bool _processing = false;

  Future<void> _confirm() async {
    setState(() => _processing = true);
    try {
      // SDD: processPayment()
      await _controller.processPayment(
        studentID: widget.userID,
        amount: widget.amount,
        paymentMethod: widget.paymentMethod,
        referenceNumber: widget.referenceNumber,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment processed successfully.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        context.go(
          RouteNames.tuitionDashboard,
          extra: {'userID': widget.userID, 'fullName': widget.fullName},
        );
      }
    } catch (e) {
      setState(() => _processing = false);
      if (mounted) {
        context.go(
          RouteNames.paymentError,
          extra: {
            'userID': widget.userID,
            'fullName': widget.fullName,
            'message': e.toString().replaceAll('Exception: ', ''),
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Confirm Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _processing
              ? null
              : () => context.go(
                    RouteNames.paymentForm,
                    extra: {
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                      'outstandingAmount': widget.amount,
                    },
                  ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment Summary', style: AppTheme.heading2),
            const SizedBox(height: 4),
            const Text(
              'Please review before confirming.',
              style: AppTheme.bodySecondary,
            ),
            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppTheme.accentTeal, width: 0.8),
              ),
              child: Column(
                children: [
                  _SummaryRow('Amount',
                      'RM ${widget.amount.toStringAsFixed(2)}',
                      large: true),
                  const Divider(color: AppTheme.borderColor, height: 24),
                  _SummaryRow('Method', widget.paymentMethod),
                  const SizedBox(height: 8),
                  _SummaryRow('Reference', widget.referenceNumber),
                  const SizedBox(height: 8),
                  _SummaryRow('Date', _today()),
                ],
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              style: AppTheme.primaryButtonStyle,
              onPressed: _processing ? null : _confirm,
              child: _processing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.backgroundPrimary)),
                    )
                  : const Text('Confirm & Pay'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: AppTheme.secondaryButtonStyle,
              onPressed: _processing
                  ? null
                  : () => context.go(
                        RouteNames.paymentForm,
                        extra: {
                          'userID': widget.userID,
                          'fullName': widget.fullName,
                          'outstandingAmount': widget.amount,
                        },
                      ),
              child: const Text('Edit Details'),
            ),
          ],
        ),
      ),
    );
  }

  String _today() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool large;

  const _SummaryRow(this.label, this.value, {this.large = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.bodySecondary),
        Text(
          value,
          style: large
              ? AppTheme.heading2.copyWith(color: AppTheme.accentTeal)
              : AppTheme.bodyPrimary.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
