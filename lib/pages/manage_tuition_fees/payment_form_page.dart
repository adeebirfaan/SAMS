// PaymentFormPage [PKG-SAMS-007-002]
// SDD Algorithm:
// 1. DisplayPaymentForm() — input fields for amount, method, reference
// 2. capturePaymentDetails() — validate all fields
// 3. validatePaymentDetails() → confirmPayment on success
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/tuition_fee_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class PaymentFormPage extends StatefulWidget {
  final int userID;
  final String fullName;
  final double outstandingAmount;

  const PaymentFormPage({
    super.key,
    required this.userID,
    required this.fullName,
    required this.outstandingAmount,
  });

  @override
  State<PaymentFormPage> createState() => _PaymentFormPageState();
}

class _PaymentFormPageState extends State<PaymentFormPage> {
  final _controller = TuitionFeeController();
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  String? _selectedMethod;
  DateTime? _selectedDate;

  final List<String> _paymentMethods = [
    'Online Banking',
    'Debit/Credit Card',
    'Bank Transfer',
    'e-Wallet',
  ];

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = widget.outstandingAmount.toStringAsFixed(2);
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _proceed() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    // SDD: validatePaymentDetails() + MapsToConfirmPayment()
    final valid = _controller.validatePaymentDetails(
      amount: amount,
      paymentMethod: _selectedMethod!,
      referenceNumber: _refCtrl.text.trim(),
      paymentDate: _selectedDate!,
    );
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Invalid payment details. Please check and try again.'),
            backgroundColor: AppTheme.errorRed),
      );
      return;
    }
    context.go(
      RouteNames.confirmPayment,
      extra: {
        'userID': widget.userID,
        'fullName': widget.fullName,
        'amount': amount,
        'paymentMethod': _selectedMethod,
        'referenceNumber': _refCtrl.text.trim(),
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: AppTheme.accentTeal),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Payment Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.tuitionDashboard,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Outstanding: RM ${widget.outstandingAmount.toStringAsFixed(2)}',
                style: AppTheme.heading3.copyWith(color: AppTheme.accentTeal),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _amountCtrl,
                style: AppTheme.bodyPrimary,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: AppTheme.inputDecoration('Amount (RM)',
                    hint: 'Enter amount to pay'),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  if (parsed > widget.outstandingAmount) {
                    return 'Amount cannot exceed outstanding balance';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedMethod,
                style: AppTheme.bodyPrimary,
                dropdownColor: AppTheme.backgroundTertiary,
                decoration: AppTheme.inputDecoration('Payment Method'),
                items: _paymentMethods
                    .map((m) =>
                        DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedMethod = v),
                validator: (v) =>
                    v == null ? 'Please select a payment method' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _refCtrl,
                style: AppTheme.bodyPrimary,
                decoration: AppTheme.inputDecoration('Reference Number',
                    hint: 'Bank reference or transaction ID'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Reference number is required'
                    : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: AppTheme.inputDecoration('Payment Date'),
                  child: Text(
                    _selectedDate != null
                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                        : 'Select date',
                    style: _selectedDate != null
                        ? AppTheme.bodyPrimary
                        : AppTheme.bodySecondary,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: AppTheme.primaryButtonStyle,
                onPressed: _proceed,
                child: const Text('Review Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
