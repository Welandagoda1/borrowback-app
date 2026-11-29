import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Abstraction for uploading item photos.
abstract class StorageService {
  Future<String> uploadItemPhoto({
    required String itemId,
    required File file,
  });
}

/// Firebase Cloud Storage implementation of [StorageService].
class FirebaseStorageService implements StorageService {
  FirebaseStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  @override
  Future<String> uploadItemPhoto({
    required String itemId,
    required File file,
  }) async {
    final ref = _storage.ref().child('item_photos/$itemId.jpg');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }
}
