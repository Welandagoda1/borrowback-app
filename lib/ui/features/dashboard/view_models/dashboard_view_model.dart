import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/domain/models/loan.dart';

/// ViewModel for the main Dashboard screen (lent, borrowed, overdue, returned).
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required LoanRepository loanRepository,
    required String userId,
  })  : _loanRepository = loanRepository,
        _userId = userId {
    _subscribe();
  }

  final LoanRepository _loanRepository;
  final String _userId;
  StreamSubscription<List<Loan>>? _subscription;

  List<Loan> _allLoans = [];
  bool _isLoading = true;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get userId => _userId;

  List<Loan> get lentLoans => _allLoans
      .where((l) => l.ownerId == _userId && l.status != LoanStatus.returned)
      .toList();

  List<Loan> get borrowedLoans => _allLoans
      .where((l) => l.borrowerId == _userId && l.status != LoanStatus.returned)
      .toList();

  List<Loan> get overdueLoans =>
      _allLoans.where((l) => l.isOverdue()).toList();

  List<Loan> get returnedLoans =>
      _allLoans.where((l) => l.status == LoanStatus.returned).toList();

  List<Loan> get upcomingReminders => _allLoans
      .where((l) =>
          l.status != LoanStatus.returned &&
          l.status != LoanStatus.pendingHandover)
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  void _subscribe() {
    _subscription = _loanRepository.watchUserLoans(_userId).listen(
      (loans) {
        _allLoans = loans;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _isLoading = false;
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
