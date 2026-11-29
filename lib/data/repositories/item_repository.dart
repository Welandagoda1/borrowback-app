import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:borrowback/domain/models/item.dart';
import 'firestore_date_utils.dart';

/// Abstraction for managing item records.
abstract class ItemRepository {
  Future<void> createItem(Item item);
  Future<Item?> getItem(String itemId);
  Stream<List<Item>> watchOwnedItems(String ownerId);
}

/// Cloud Firestore implementation of [ItemRepository].
class FirestoreItemRepository implements ItemRepository {
  FirestoreItemRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _firestore.collection('items');

  @override
  Future<void> createItem(Item item) async {
    final data = item.toMap()..['createdAt'] = toTimestamp(item.createdAt);
    await _itemsRef.doc(item.id).set(data);
  }

  @override
  Future<Item?> getItem(String itemId) async {
    final doc = await _itemsRef.doc(itemId).get();
    if (!doc.exists || doc.data() == null) return null;
    return Item.fromMap(doc.data()!);
  }

  @override
  Stream<List<Item>> watchOwnedItems(String ownerId) {
    return _itemsRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Item.fromMap(d.data())).toList());
  }
}
