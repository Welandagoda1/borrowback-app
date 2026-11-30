import 'package:flutter_test/flutter_test.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/extension_request.dart';
import 'package:borrowback/domain/models/item.dart';
import 'package:borrowback/domain/models/loan.dart';

void main() {
  group('Domain Model Validation & Behavior', () {
    test('AppUser validates email and non-empty fields', () {
      expect(
        () => AppUser(uid: 'u1', name: 'Sennath', email: 'invalid-email'),
        throwsArgumentError,
      );

      final user = AppUser(
        uid: 'u1',
        name: 'J.M.H Sennath',
        email: 'sennath@students.nsbm.ac.lk',
        indexNumber: '36604',
      );
      expect(user.toMap()['indexNumber'], '36604');
    });

    test('Item enforces name length bounds', () {
      expect(
        () => Item(
          id: 'i1',
          ownerId: 'u1',
          name: '',
          description: 'Desc',
          conditionNotes: 'Good',
        ),
        throwsArgumentError,
      );
    });

    test('Loan detects overdue state and extension eligibility', () {
      final pastDue = DateTime.now().subtract(const Duration(days: 2));
      final activeOverdue = Loan(
        id: 'l1',
        itemId: 'i1',
        itemName: 'Casio fx-991EX',
        ownerId: 'u1',
        ownerName: 'Sennath',
        borrowerId: 'u2',
        borrowerName: 'Methsara',
        status: LoanStatus.active,
        dueDate: pastDue,
      );

      expect(activeOverdue.isOverdue(), isTrue);
      expect(activeOverdue.canRequestExtension, isTrue);

      final returned = activeOverdue.copyWith(
        status: LoanStatus.returned,
        returnedAt: DateTime.now(),
      );
      expect(returned.isOverdue(), isFalse);
      expect(returned.canRequestExtension, isFalse);
    });

    test('ExtensionRequest requires a non-empty reason', () {
      expect(
        () => ExtensionRequest(
          id: 'e1',
          loanId: 'l1',
          requesterId: 'u2',
          requestedDueDate: DateTime.now().add(const Duration(days: 5)),
          reason: '   ',
        ),
        throwsArgumentError,
      );
    });
  });
}
