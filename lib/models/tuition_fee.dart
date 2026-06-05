import 'package:cloud_firestore/cloud_firestore.dart';

// TuitionFee [PKG-SAMS-009-006 / PKG-SAMS-001-009]
// Stores tuition fee and payment-related data including outstanding balance,
// payment transactions, history, status, and notifications.
class TuitionFee {
  final int tuitionFeeID;
  final int studentID;
  final double totalAmount;
  final double paidAmount;
  final double outstandingAmount;
  final String paymentStatus; // Paid, Unpaid, Partial
  final DateTime? paymentDate;

  const TuitionFee({
    required this.tuitionFeeID,
    required this.studentID,
    required this.totalAmount,
    required this.paidAmount,
    required this.outstandingAmount,
    required this.paymentStatus,
    this.paymentDate,
  });

  // SDD: calculateOutstandingAmount() — Calculates unpaid amount
  double calculateOutstandingAmount() {
    return totalAmount - paidAmount;
  }

  // SDD: updatePaymentStatus() — Returns updated status string based on paid amount
  String updatePaymentStatus() {
    final outstanding = calculateOutstandingAmount();
    if (outstanding <= 0) return 'Paid';
    if (paidAmount > 0) return 'Partial';
    return 'Unpaid';
  }

  // SDD: toMap()
  Map<String, dynamic> toMap() => {
    'tuitionFeeID': tuitionFeeID,
    'studentID': studentID,
    'totalAmount': totalAmount,
    'paidAmount': paidAmount,
    'outstandingAmount': outstandingAmount,
    'paymentStatus': paymentStatus,
    'paymentDate': paymentDate != null ? Timestamp.fromDate(paymentDate!) : null,
  };

  // SDD: fromMap()
  factory TuitionFee.fromMap(Map<String, dynamic> map) => TuitionFee(
    tuitionFeeID: map['tuitionFeeID'] as int,
    studentID: map['studentID'] as int,
    totalAmount: (map['totalAmount'] as num).toDouble(),
    paidAmount: (map['paidAmount'] as num).toDouble(),
    outstandingAmount: (map['outstandingAmount'] as num).toDouble(),
    paymentStatus: map['paymentStatus'] as String,
    paymentDate: map['paymentDate'] != null
        ? (map['paymentDate'] as Timestamp).toDate()
        : null,
  );

  factory TuitionFee.fromFirestore(DocumentSnapshot doc) =>
      TuitionFee.fromMap(doc.data() as Map<String, dynamic>);
}
