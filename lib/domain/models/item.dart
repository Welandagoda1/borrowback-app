/// Domain model representing a personal item available for lending.
class Item {
  Item({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.conditionNotes,
    this.photoUrl = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    if (name.trim().isEmpty || name.trim().length > 100) {
      throw ArgumentError('Item name must be between 1 and 100 characters.');
    }
    if (ownerId.trim().isEmpty) {
      throw ArgumentError('Owner ID cannot be empty.');
    }
  }

  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String conditionNotes;
  final String photoUrl;
  final DateTime createdAt;

  Item copyWith({
    String? name,
    String? description,
    String? conditionNotes,
    String? photoUrl,
  }) {
    return Item(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      conditionNotes: conditionNotes ?? this.conditionNotes,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'conditionNotes': conditionNotes,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as String,
      ownerId: map['ownerId'] as String,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      conditionNotes: (map['conditionNotes'] as String?) ?? '',
      photoUrl: (map['photoUrl'] as String?) ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
