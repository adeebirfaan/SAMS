// PaymentHistoryPage [PKG-SAMS-007-004]
// SDD Algorithm:
// 1. DisplayPaymentHistory() — load all payment transactions for student
// 2. displayPaymentHistory() — call controller.getPaymentHistory()
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/tuition_fee_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PaymentHistoryPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const PaymentHistoryPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  final _controller = TuitionFeeController();
  bool _loading = true;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    // SDD: displayPaymentHistory()
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final history = await _controller.getPaymentHistory(widget.userID);
      if (mounted) {
        setState(() {
          _history = history;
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
        title: const Text('Payment History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.tuitionDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _history.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          color: AppTheme.textHint, size: 64),
                      SizedBox(height: 16),
                      Text('No payment records found.',
                          style: AppTheme.bodySecondary),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final txn = _history[index];
                    final amount =
                        (txn['amount'] as num?)?.toDouble() ?? 0.0;
                    final method =
                        txn['paymentMethod'] as String? ?? '-';
                    final ref =
                        txn['referenceNumber'] as String? ?? '-';
                    final date =
                        txn['paymentDate'] as String? ?? '';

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
                            child: const Icon(Icons.check_circle_outline,
                                color: AppTheme.successGreen, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(method, style: AppTheme.heading3),
                                Text('Ref: $ref',
                                    style: AppTheme.caption),
                                if (date.isNotEmpty)
                                  Text(
                                    date.length > 10
                                        ? date.substring(0, 10)
                                        : date,
                                    style: AppTheme.caption,
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            'RM ${amount.toStringAsFixed(2)}',
                            style: AppTheme.heading3.copyWith(
                                color: AppTheme.successGreen),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
