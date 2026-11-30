import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:borrowback/domain/models/extension_request.dart';
import 'package:borrowback/domain/models/loan.dart';
import 'firestore_date_utils.dart';

/// Abstraction for loan lifecycle and extension request operations.
abstract class LoanRepository {
  Future<void> createPendingLoan(Loan loan);
  Future<Loan?> getLoan(String loanId);
  Stream<List<Loan>> watchUserLoans(String userId);
  Future<void> claimLoanViaQr({
    required String loanId,
    required String borrowerId,
    required String borrowerName,
  });
  Future<void> markBorrowerReturned(String loanId);
  Future<void> confirmOwnerReceipt(String loanId);
  Future<void> requestExtension(ExtensionRequest request);
  Stream<List<ExtensionRequest>> watchExtensions(String loanId);
  Future<void> respondToExtension({
    required String loanId,
    required ExtensionRequest request,
    required bool approve,
  });
}

/// Cloud Firestore implementation of [LoanRepository].
class FirestoreLoanRepository implements LoanRepository {
  FirestoreLoanRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _loansRef =>
      _firestore.collection('loans');

  @override
  Future<void> createPendingLoan(Loan loan) async {
    final data = loan.toMap()
      ..['dueDate'] = toTimestamp(loan.dueDate)
      ..['createdAt'] = toTimestamp(loan.createdAt)
      ..['returnedAt'] = null;
    await _loansRef.doc(loan.id).set(data);
  }

  Loan _loanFromDoc(Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['dueDate'] = parseFirestoreDate(raw['dueDate']).toIso8601String();
    normalized['createdAt'] =
        parseFirestoreDate(raw['createdAt']).toIso8601String();
    if (raw['returnedAt'] != null) {
      normalized['returnedAt'] =
          parseFirestoreDate(raw['returnedAt']).toIso8601String();
    }
    return Loan.fromMap(normalized);
  }

  @override
  Future<Loan?> getLoan(String loanId) async {
    final doc = await _loansRef.doc(loanId).get();
    if (!doc.exists || doc.data() == null) return null;
    return _loanFromDoc(doc.data()!);
  }

  @override
  Stream<List<Loan>> watchUserLoans(String userId) {
    // Combine loans where the user is either owner or borrower.
    final ownerStream =
        _loansRef.where('ownerId', isEqualTo: userId).snapshots();
    final borrowerStream =
        _loansRef.where('borrowerId', isEqualTo: userId).snapshots();

    late StreamController<List<Loan>> controller;
    List<Loan> ownerLoans = [];
    List<Loan> borrowerLoans = [];

    void emitMerged() {
      final merged = <String, Loan>{};
      for (final loan in ownerLoans) {
        merged[loan.id] = loan;
      }
      for (final loan in borrowerLoans) {
        merged[loan.id] = loan;
      }
      final list = merged.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (!controller.isClosed) {
        controller.add(list);
      }
    }

    StreamSubscription? sub1;
    StreamSubscription? sub2;

    controller = StreamController<List<Loan>>(
      onListen: () {
        sub1 = ownerStream.listen(
          (snap) {
            ownerLoans = snap.docs.map((d) => _loanFromDoc(d.data())).toList();
            emitMerged();
          },
          onError: controller.addError,
        );
        sub2 = borrowerStream.listen(
          (snap) {
            borrowerLoans =
                snap.docs.map((d) => _loanFromDoc(d.data())).toList();
            emitMerged();
          },
          onError: controller.addError,
        );
      },
      onCancel: () {
        sub1?.cancel();
        sub2?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> claimLoanViaQr({
    required String loanId,
    required String borrowerId,
    required String borrowerName,
  }) async {
    await _loansRef.doc(loanId).update({
      'borrowerId': borrowerId,
      'borrowerName': borrowerName,
      'status': LoanStatus.active.value,
    });
  }

  @override
  Future<void> markBorrowerReturned(String loanId) async {
    await _loansRef.doc(loanId).update({
      'status': LoanStatus.returnPending.value,
    });
  }

  @override
  Future<void> confirmOwnerReceipt(String loanId) async {
    await _loansRef.doc(loanId).update({
      'status': LoanStatus.returned.value,
      'returnedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> requestExtension(ExtensionRequest request) async {
    final data = request.toMap()
      ..['requestedDueDate'] = toTimestamp(request.requestedDueDate)
      ..['createdAt'] = toTimestamp(request.createdAt);
    await _loansRef
        .doc(request.loanId)
        .collection('extensionRequests')
        .doc(request.id)
        .set(data);
  }

  @override
  Stream<List<ExtensionRequest>> watchExtensions(String loanId) {
    return _loansRef
        .doc(loanId)
        .collection('extensionRequests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final raw = Map<String, dynamic>.from(d.data());
              raw['requestedDueDate'] =
                  parseFirestoreDate(raw['requestedDueDate']).toIso8601String();
              raw['createdAt'] =
                  parseFirestoreDate(raw['createdAt']).toIso8601String();
              return ExtensionRequest.fromMap(raw);
            }).toList());
  }

  @override
  Future<void> respondToExtension({
    required String loanId,
    required ExtensionRequest request,
    required bool approve,
  }) async {
    final batch = _firestore.batch();
    final reqRef = _loansRef
        .doc(loanId)
        .collection('extensionRequests')
        .doc(request.id);

    batch.update(reqRef, {
      'status': approve
          ? ExtensionStatus.approved.value
          : ExtensionStatus.declined.value,
    });

    if (approve) {
      batch.update(_loansRef.doc(loanId), {
        'dueDate': toTimestamp(request.requestedDueDate),
      });
    }

    await batch.commit();
  }
}
