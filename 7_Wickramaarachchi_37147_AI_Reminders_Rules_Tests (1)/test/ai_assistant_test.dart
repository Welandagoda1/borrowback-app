import 'package:flutter_test/flutter_test.dart';
import 'package:borrowback/data/services/ai_assistant_service.dart';
import 'package:borrowback/domain/models/loan.dart';

void main() {
  test('AiAssistantService offline fallback summarizes overdue loans',
      () async {
    final service = AiAssistantService(apiKey: '');
    final loans = [
      Loan(
        id: 'l1',
        itemId: 'i1',
        itemName: 'Scientific Calculator',
        ownerId: 'u1',
        ownerName: 'Sennath',
        borrowerId: 'u2',
        borrowerName: 'Methsara',
        status: LoanStatus.active,
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    final reply = await service.askAssistant(
      prompt: 'Summarize my overdue items',
      loans: loans,
    );

    expect(reply, contains('Scientific Calculator'));
    expect(reply, contains('1 overdue'));
  });
}
