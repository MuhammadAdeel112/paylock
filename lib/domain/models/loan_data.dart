import 'enums.dart';

/// Represents the loan details and device state.
class LoanData {
  final String loanId;
  final double totalAmount;
  final double paidAmount;
  final double remainingDues;
  final DateTime nextInstallmentDate;
  final DeviceState deviceState;

  LoanData({
    required this.loanId,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingDues,
    required this.nextInstallmentDate,
    required this.deviceState,
  });

  factory LoanData.fromJson(Map<String, dynamic> json) {
    return LoanData(
      loanId: json['loan_id'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      paidAmount: (json['paid_amount'] as num).toDouble(),
      remainingDues: (json['remaining_dues'] as num).toDouble(),
      nextInstallmentDate: DateTime.parse(json['next_installment_date'] as String),
      deviceState: DeviceState.values.firstWhere(
        (e) => e.name == json['device_state'],
        orElse: () => DeviceState.active,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'loan_id': loanId,
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'remaining_dues': remainingDues,
      'next_installment_date': nextInstallmentDate.toIso8601String(),
      'device_state': deviceState.name,
    };
  }

  LoanData copyWith({
    String? loanId,
    double? totalAmount,
    double? paidAmount,
    double? remainingDues,
    DateTime? nextInstallmentDate,
    DeviceState? deviceState,
  }) {
    return LoanData(
      loanId: loanId ?? this.loanId,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      remainingDues: remainingDues ?? this.remainingDues,
      nextInstallmentDate: nextInstallmentDate ?? this.nextInstallmentDate,
      deviceState: deviceState ?? this.deviceState,
    );
  }
}
