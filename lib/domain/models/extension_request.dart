/// Status of a borrower's due-date extension request.
enum ExtensionStatus {
  pending('pending', 'Pending Approval'),
  approved('approved', 'Approved'),
  declined('declined', 'Declined');

  const ExtensionStatus(this.value, this.label);
  final String value;
  final String label;

  static ExtensionStatus fromValue(String value) {
    return ExtensionStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => ExtensionStatus.pending,
    );
  }
}

/// Domain model representing a return-date extension request.
class ExtensionRequest {
  ExtensionRequest({
    required this.id,
    required this.loanId,
    required this.requesterId,
    required this.requestedDueDate,
    required this.reason,
    this.status = ExtensionStatus.pending,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    if (reason.trim().isEmpty) {
      throw ArgumentError('A reason is required for an extension request.');
    }
  }

  final String id;
  final String loanId;
  final String requesterId;
  final DateTime requestedDueDate;
  final String reason;
  final ExtensionStatus status;
  final DateTime createdAt;

  ExtensionRequest copyWith({ExtensionStatus? status}) {
    return ExtensionRequest(
      id: id,
      loanId: loanId,
      requesterId: requesterId,
      requestedDueDate: requestedDueDate,
      reason: reason,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loanId': loanId,
      'requesterId': requesterId,
      'requestedDueDate': requestedDueDate.toIso8601String(),
      'reason': reason,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ExtensionRequest.fromMap(Map<String, dynamic> map) {
    return ExtensionRequest(
      id: map['id'] as String,
      loanId: map['loanId'] as String,
      requesterId: map['requesterId'] as String,
      requestedDueDate: DateTime.parse(map['requestedDueDate'].toString()),
      reason: (map['reason'] as String?) ?? '',
      status: ExtensionStatus.fromValue((map['status'] as String?) ?? 'pending'),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
