/// Lifecycle states of a BorrowBack loan.
enum LoanStatus {
  pendingHandover('pending_handover', 'Pending QR Handover'),
  active('active', 'Active'),
  returnPending('return_pending', 'Return Pending'),
  returned('returned', 'Returned');

  const LoanStatus(this.value, this.label);
  final String value;
  final String label;

  static LoanStatus fromValue(String value) {
    return LoanStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => LoanStatus.pendingHandover,
    );
  }
}

/// Domain model representing a lending transaction between owner and borrower.
class Loan {
  Loan({
    required this.id,
    required this.itemId,
    required this.itemName,
    this.itemPhotoUrl = '',
    this.conditionNotes = '',
    required this.ownerId,
    required this.ownerName,
    this.borrowerId = '',
    this.borrowerName = '',
    this.status = LoanStatus.pendingHandover,
    required this.dueDate,
    DateTime? createdAt,
    this.returnedAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError('Owner ID is required for a loan.');
    }
    if (itemName.trim().isEmpty) {
      throw ArgumentError('Item name is required for a loan.');
    }
  }

  final String id;
  final String itemId;
  final String itemName;
  final String itemPhotoUrl;
  final String conditionNotes;
  final String ownerId;
  final String ownerName;
  final String borrowerId;
  final String borrowerName;
  final LoanStatus status;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime? returnedAt;

  /// Returns true when an active or return-pending loan has passed its due date.
  bool isOverdue([DateTime? now]) {
    if (status == LoanStatus.returned || status == LoanStatus.pendingHandover) {
      return false;
    }
    final reference = now ?? DateTime.now();
    return reference.isAfter(dueDate);
  }

  /// Whole days remaining until due date (negative when overdue).
  int daysRemaining([DateTime? now]) {
    final reference = now ?? DateTime.now();
    return dueDate.difference(reference).inDays;
  }

  bool get canRequestExtension =>
      status == LoanStatus.active && borrowerId.isNotEmpty;

  Loan copyWith({
    String? borrowerId,
    String? borrowerName,
    LoanStatus? status,
    DateTime? dueDate,
    DateTime? returnedAt,
  }) {
    return Loan(
      id: id,
      itemId: itemId,
      itemName: itemName,
      itemPhotoUrl: itemPhotoUrl,
      conditionNotes: conditionNotes,
      ownerId: ownerId,
      ownerName: ownerName,
      borrowerId: borrowerId ?? this.borrowerId,
      borrowerName: borrowerName ?? this.borrowerName,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      returnedAt: returnedAt ?? this.returnedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'itemPhotoUrl': itemPhotoUrl,
      'conditionNotes': conditionNotes,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'borrowerId': borrowerId,
      'borrowerName': borrowerName,
      'status': status.value,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'returnedAt': returnedAt?.toIso8601String(),
    };
  }

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'] as String,
      itemId: map['itemId'] as String,
      itemName: map['itemName'] as String,
      itemPhotoUrl: (map['itemPhotoUrl'] as String?) ?? '',
      conditionNotes: (map['conditionNotes'] as String?) ?? '',
      ownerId: map['ownerId'] as String,
      ownerName: (map['ownerName'] as String?) ?? 'Owner',
      borrowerId: (map['borrowerId'] as String?) ?? '',
      borrowerName: (map['borrowerName'] as String?) ?? '',
      status: LoanStatus.fromValue((map['status'] as String?) ?? 'pending_handover'),
      dueDate: DateTime.parse(map['dueDate'].toString()),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      returnedAt: map['returnedAt'] != null
          ? DateTime.tryParse(map['returnedAt'].toString())
          : null,
    );
  }
}
