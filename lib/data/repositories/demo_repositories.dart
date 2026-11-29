import 'dart:async';
import 'dart:io';
import '../../domain/models/app_user.dart';
import '../../domain/models/extension_request.dart';
import '../../domain/models/item.dart';
import '../../domain/models/loan.dart';
import '../services/storage_service.dart';
import 'auth_repository.dart';
import 'item_repository.dart';
import 'loan_repository.dart';

/// In-memory [AuthRepository] used when Firebase is not yet configured.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository() {
    _currentUser = AppUser(
      uid: 'demo_sennath',
      name: 'J.M.H Sennath',
      email: 'sennath@students.nsbm.ac.lk',
      indexNumber: '36604',
    );
  }

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    _currentUser = AppUser(
      uid: 'demo_sennath',
      name: email.split('@').first,
      email: email.trim(),
      indexNumber: '36604',
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String? indexNumber,
  }) async {
    _currentUser = AppUser(
      uid: 'demo_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      indexNumber: indexNumber?.trim(),
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}

/// In-memory [ItemRepository] for demo mode.
class DemoItemRepository implements ItemRepository {
  final List<Item> _items = [];
  final _controller = StreamController<List<Item>>.broadcast();

  @override
  Future<void> createItem(Item item) async {
    _items.insert(0, item);
    _controller.add(List.unmodifiable(_items));
  }

  @override
  Future<Item?> getItem(String itemId) async {
    try {
      return _items.firstWhere((i) => i.id == itemId);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<List<Item>> watchOwnedItems(String ownerId) async* {
    yield _items.where((i) => i.ownerId == ownerId).toList();
    yield* _controller.stream.map(
      (list) => list.where((i) => i.ownerId == ownerId).toList(),
    );
  }
}

/// In-memory [LoanRepository] pre-seeded with realistic BorrowBack loans.
class DemoLoanRepository implements LoanRepository {
  DemoLoanRepository() {
    final now = DateTime.now();
    _loans.addAll([
      Loan(
        id: 'loan_demo_1',
        itemId: 'item_1',
        itemName: 'Casio fx-991EX Calculator',
        conditionNotes: 'Good condition, includes slide cover',
        ownerId: 'demo_sennath',
        ownerName: 'J.M.H Sennath',
        borrowerId: 'demo_methsara',
        borrowerName: 'T.G.M Methsara',
        status: LoanStatus.active,
        dueDate: now.add(const Duration(days: 3)),
      ),
      Loan(
        id: 'loan_demo_2',
        itemId: 'item_2',
        itemName: 'Data Structures Textbook',
        conditionNotes: 'No highlights, clean pages',
        ownerId: 'demo_adikari',
        ownerName: 'A.P.C.S Adikari',
        borrowerId: 'demo_sennath',
        borrowerName: 'J.M.H Sennath',
        status: LoanStatus.active,
        dueDate: now.subtract(const Duration(days: 2)), // Overdue!
      ),
      Loan(
        id: 'loan_demo_3',
        itemId: 'item_3',
        itemName: '65W USB-C Laptop Charger',
        conditionNotes: 'Original Dell adapter',
        ownerId: 'demo_sennath',
        ownerName: 'J.M.H Sennath',
        borrowerId: 'demo_pramuditha',
        borrowerName: 'N.L.C Pramuditha',
        status: LoanStatus.returnPending,
        dueDate: now.add(const Duration(days: 1)),
      ),
      Loan(
        id: 'loan_demo_4',
        itemId: 'item_4',
        itemName: 'Arduino Uno Starter Kit',
        conditionNotes: 'All jumper wires included',
        ownerId: 'demo_sennath',
        ownerName: 'J.M.H Sennath',
        borrowerId: 'demo_yatawara',
        borrowerName: 'D.C.S Yatawara',
        status: LoanStatus.returned,
        dueDate: now.subtract(const Duration(days: 5)),
        returnedAt: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  final List<Loan> _loans = [];
  final Map<String, List<ExtensionRequest>> _extensions = {};
  final _loansController = StreamController<List<Loan>>.broadcast();
  final _extController = StreamController<List<ExtensionRequest>>.broadcast();

  void _emitLoans() => _loansController.add(List.unmodifiable(_loans));

  @override
  Future<void> createPendingLoan(Loan loan) async {
    _loans.insert(0, loan);
    _emitLoans();
  }

  @override
  Future<Loan?> getLoan(String loanId) async {
    try {
      return _loans.firstWhere((l) => l.id == loanId);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<List<Loan>> watchUserLoans(String userId) async* {
    List<Loan> filter(List<Loan> all) => all
        .where((l) => l.ownerId == userId || l.borrowerId == userId)
        .toList();
    yield filter(_loans);
    yield* _loansController.stream.map(filter);
  }

  @override
  Future<void> claimLoanViaQr({
    required String loanId,
    required String borrowerId,
    required String borrowerName,
  }) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      _loans[idx] = _loans[idx].copyWith(
        borrowerId: borrowerId,
        borrowerName: borrowerName,
        status: LoanStatus.active,
      );
      _emitLoans();
    }
  }

  @override
  Future<void> markBorrowerReturned(String loanId) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      _loans[idx] = _loans[idx].copyWith(status: LoanStatus.returnPending);
      _emitLoans();
    }
  }

  @override
  Future<void> confirmOwnerReceipt(String loanId) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx != -1) {
      _loans[idx] = _loans[idx].copyWith(
        status: LoanStatus.returned,
        returnedAt: DateTime.now(),
      );
      _emitLoans();
    }
  }

  @override
  Future<void> requestExtension(ExtensionRequest request) async {
    final list = _extensions.putIfAbsent(request.loanId, () => []);
    list.insert(0, request);
    _extController.add(List.unmodifiable(list));
  }

  @override
  Stream<List<ExtensionRequest>> watchExtensions(String loanId) async* {
    yield List.unmodifiable(_extensions[loanId] ?? []);
    yield* _extController.stream.map(
      (_) => List.unmodifiable(_extensions[loanId] ?? []),
    );
  }

  @override
  Future<void> respondToExtension({
    required String loanId,
    required ExtensionRequest request,
    required bool approve,
  }) async {
    final list = _extensions[loanId];
    if (list != null) {
      final idx = list.indexWhere((r) => r.id == request.id);
      if (idx != -1) {
        list[idx] = list[idx].copyWith(
          status:
              approve ? ExtensionStatus.approved : ExtensionStatus.declined,
        );
        _extController.add(List.unmodifiable(list));
      }
    }
    if (approve) {
      final loanIdx = _loans.indexWhere((l) => l.id == loanId);
      if (loanIdx != -1) {
        _loans[loanIdx] =
            _loans[loanIdx].copyWith(dueDate: request.requestedDueDate);
        _emitLoans();
      }
    }
  }
}

/// In-memory [StorageService] for demo mode.
class DemoStorageService implements StorageService {
  @override
  Future<String> uploadItemPhoto({
    required String itemId,
    required File file,
  }) async {
    return '';
  }
}
