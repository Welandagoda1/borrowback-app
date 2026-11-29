import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/domain/models/extension_request.dart';
import 'package:borrowback/domain/models/loan.dart';

/// ViewModel managing actions on a single [Loan] (extensions, return confirmation).
class LoanDetailViewModel extends ChangeNotifier {
  LoanDetailViewModel({
    required LoanRepository loanRepository,
    required String loanId,
  })  : _loanRepository = loanRepository,
        _loanId = loanId {
    _subscribeExtensions();
  }

  final LoanRepository _loanRepository;
  final String _loanId;
  StreamSubscription<List<ExtensionRequest>>? _extSub;

  List<ExtensionRequest> _extensions = [];
  bool _isBusy = false;
  String? _error;

  List<ExtensionRequest> get extensions => _extensions;
  bool get isBusy => _isBusy;
  String? get error => _error;

  void _subscribeExtensions() {
    _extSub = _loanRepository.watchExtensions(_loanId).listen(
      (list) {
        _extensions = list;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> requestExtension({
    required String requesterId,
    required DateTime newDueDate,
    required String reason,
  }) async {
    return _runGuarded(() async {
      final req = ExtensionRequest(
        id: 'ext_${DateTime.now().millisecondsSinceEpoch}',
        loanId: _loanId,
        requesterId: requesterId,
        requestedDueDate: newDueDate,
        reason: reason.trim(),
      );
      await _loanRepository.requestExtension(req);
    });
  }

  Future<bool> respondToExtension({
    required ExtensionRequest request,
    required bool approve,
  }) async {
    return _runGuarded(() async {
      await _loanRepository.respondToExtension(
        loanId: _loanId,
        request: request,
        approve: approve,
      );
    });
  }

  Future<bool> markBorrowerReturned() async {
    return _runGuarded(() => _loanRepository.markBorrowerReturned(_loanId));
  }

  Future<bool> confirmOwnerReceipt() async {
    return _runGuarded(() => _loanRepository.confirmOwnerReceipt(_loanId));
  }

  Future<bool> _runGuarded(Future<void> Function() action) async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      _isBusy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _extSub?.cancel();
    super.dispose();
  }
}
