import 'package:flutter/foundation.dart';
import '../../domain/models/loan_data.dart';
import '../../data/repositories/payment_repository.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentRepository _repository;

  LoanData? _loanData;
  bool _isLoading = false;
  String? _error;

  PaymentProvider(this._repository);

  LoanData? get loanData => _loanData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLoanData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _loanData = await _repository.fetchLoanData();
    } catch (e) {
      _error = 'Failed to load loan data.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> makePayment(double amount) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _repository.processPayment(amount);
      if (success) {
        // Refresh loan data after successful payment
        await loadLoanData();
        return true;
      } else {
        _error = 'Payment failed.';
      }
    } catch (e) {
      _error = 'An error occurred during payment processing.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
