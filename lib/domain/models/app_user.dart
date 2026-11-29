/// Domain model representing a registered BorrowBack user.
class AppUser {
  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.indexNumber,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    if (uid.trim().isEmpty) {
      throw ArgumentError('User UID cannot be empty.');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError('User name cannot be empty.');
    }
    if (!email.contains('@')) {
      throw ArgumentError('Invalid email address.');
    }
  }

  final String uid;
  final String name;
  final String email;
  final String? indexNumber;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'indexNumber': indexNumber,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      indexNumber: map['indexNumber'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
