import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:borrowback/data/repositories/item_repository.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/data/services/notification_service.dart';
import 'package:borrowback/data/services/storage_service.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/item.dart';
import 'package:borrowback/domain/models/loan.dart';

/// ViewModel for creating a new item record and pending QR handover loan.
class AddItemViewModel extends ChangeNotifier {
  AddItemViewModel({
    required ItemRepository itemRepository,
    required LoanRepository loanRepository,
    required StorageService storageService,
    required NotificationService notificationService,
  })  : _itemRepository = itemRepository,
        _loanRepository = loanRepository,
        _storageService = storageService,
        _notificationService = notificationService;

  final ItemRepository _itemRepository;
  final LoanRepository _loanRepository;
  final StorageService _storageService;
  final NotificationService _notificationService;

  bool _isSubmitting = false;
  String? _error;

  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  Future<Loan?> createItemAndPendingLoan({
    required AppUser owner,
    required String name,
    required String description,
    required String conditionNotes,
    required DateTime dueDate,
    File? photoFile,
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final itemId = 'item_${owner.uid}_$now';
      final loanId = 'loan_${owner.uid}_$now';

      String photoUrl = '';
      if (photoFile != null) {
        photoUrl = await _storageService.uploadItemPhoto(
          itemId: itemId,
          file: photoFile,
        );
      }

      final item = Item(
        id: itemId,
        ownerId: owner.uid,
        name: name.trim(),
        description: description.trim(),
        conditionNotes: conditionNotes.trim(),
        photoUrl: photoUrl,
      );

      final loan = Loan(
        id: loanId,
        itemId: itemId,
        itemName: item.name,
        itemPhotoUrl: photoUrl,
        conditionNotes: item.conditionNotes,
        ownerId: owner.uid,
        ownerName: owner.name,
        dueDate: dueDate,
      );

      await _itemRepository.createItem(item);
      await _loanRepository.createPendingLoan(loan);
      await _notificationService.scheduleDueReminder(
        notificationId: loanId.hashCode,
        itemName: item.name,
        dueDate: dueDate,
      );

      _isSubmitting = false;
      notifyListeners();
      return loan;
    } catch (e) {
      _error = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }
}
