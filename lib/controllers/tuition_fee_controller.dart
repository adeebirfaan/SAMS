import '../core/middleware/firebase_service.dart';
import '../core/middleware/payment_gateway.dart';
import '../core/middleware/notification_service.dart';
import '../models/tuition_fee.dart';

// TuitionFeeController [PKG-SAMS-008-007]
// Manages tuition fees: displaying payment status, validating payment details,
// recording transactions, retrieving history, and generating notifications.
class TuitionFeeController {
  final FirebaseService _firebaseService = FirebaseService();
  final PaymentGateway _paymentGateway = PaymentGateway();
  final NotificationService _notificationService = NotificationService();

  // SDD: displayPaymentStatus() — Retrieves tuition fee record for student
  // Used by TuitionDashboardPage. REQ-SAMS-007-001.
  Future<TuitionFee?> getTuitionFeeStatus(int studentID) async {
    try {
      final doc = await _firebaseService.getDocument(
          'tuition_fees', studentID.toString());
      if (doc == null) return null;
      return TuitionFee.fromMap(doc.data() as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  // SDD: validatePaymentDetails() — Validates input before processing
  // Called by ConfirmPaymentPage before submitting to PaymentGateway.
  bool validatePaymentDetails({
    required double amount,
    required String paymentMethod,
    required String referenceNumber,
    required DateTime paymentDate,
  }) {
    return _paymentGateway.validatePaymentDetails(
      amount: amount,
      paymentMethod: paymentMethod,
      referenceNumber: referenceNumber,
      paymentDate: paymentDate,
    );
  }

  // SDD: processPayment() — Sends validated payment to PaymentGateway,
  // then records the transaction and updates the tuition fee status.
  // Used by ConfirmPaymentPage. REQ-SAMS-007-003.
  Future<String> processPayment({
    required int studentID,
    required double amount,
    required String paymentMethod,
    required String referenceNumber,
  }) async {
    try {
      final txnID = await _paymentGateway.processPayment(
        studentID: studentID,
        amount: amount,
        paymentMethod: paymentMethod,
        referenceNumber: referenceNumber,
      );

      // Record transaction in payment_history collection
      await _firebaseService.setDocument(
        'payment_history',
        txnID,
        {
          'transactionID': txnID,
          'studentID': studentID,
          'amount': amount,
          'paymentMethod': paymentMethod,
          'referenceNumber': referenceNumber,
          'paymentDate': DateTime.now().toIso8601String(),
          'status': 'Completed',
        },
      );

      // Update tuition fee record
      await _updateTuitionFeeAfterPayment(studentID, amount);

      return txnID;
    } catch (e) {
      rethrow;
    }
  }

  // SDD: recordPaymentTransaction() — Updates the outstanding balance and status
  Future<void> _updateTuitionFeeAfterPayment(
      int studentID, double paidAmount) async {
    try {
      final current = await getTuitionFeeStatus(studentID);
      if (current == null) return;

      final newPaidAmount = current.paidAmount + paidAmount;
      final newOutstanding = current.totalAmount - newPaidAmount;
      final updatedFee = TuitionFee(
        tuitionFeeID: current.tuitionFeeID,
        studentID: current.studentID,
        totalAmount: current.totalAmount,
        paidAmount: newPaidAmount,
        outstandingAmount: newOutstanding < 0 ? 0 : newOutstanding,
        paymentStatus: newOutstanding <= 0
            ? 'Paid'
            : newPaidAmount > 0
                ? 'Partial'
                : 'Unpaid',
        paymentDate: DateTime.now(),
      );
      await _firebaseService.setDocument(
        'tuition_fees',
        studentID.toString(),
        updatedFee.toMap(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // SDD: displayPaymentHistory() — Retrieves all payment transactions for student
  // Used by PaymentHistoryPage. REQ-SAMS-007-004.
  Future<List<Map<String, dynamic>>> getPaymentHistory(int studentID) async {
    try {
      final snapshot = await _firebaseService.queryWhere(
          'payment_history', 'studentID', studentID);
      return snapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // SDD: generatePaymentNotification() — Sends payment reminder notification
  // Called by Treasury/Faculty Registrar from PaymentNotificationPage.
  // REQ-SAMS-007-005: Notify students with outstanding fees.
  Future<void> sendPaymentNotification({
    required int studentID,
    required double outstandingAmount,
  }) async {
    try {
      await _notificationService.showLocalNotification(
        title: 'Tuition Fee Reminder',
        body:
            'Your outstanding tuition fee balance is RM${outstandingAmount.toStringAsFixed(2)}. '
            'Please settle your payment to avoid academic access restriction.',
        id: studentID,
      );
    } catch (e) {
      rethrow;
    }
  }

  // SDD: getStudentsWithOutstandingFees() — Retrieves unpaid/partial students
  // Used by PaymentNotificationDetailPage for Treasury/Registrar bulk reminders.
  Future<List<TuitionFee>> getStudentsWithOutstandingFees() async {
    try {
      final snapshot =
          await _firebaseService.getCollection('tuition_fees');
      return snapshot.docs
          .map((doc) =>
              TuitionFee.fromMap(doc.data() as Map<String, dynamic>))
          .where((fee) => fee.paymentStatus != 'Paid')
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}
