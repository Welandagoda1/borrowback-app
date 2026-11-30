import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:borrowback/domain/models/loan.dart';
import 'package:borrowback/ui/core/loan_card.dart';
import 'package:borrowback/ui/core/status_badge.dart';

void main() {
  testWidgets('StatusBadge shows Overdue when active loan is past dueDate',
      (WidgetTester tester) async {
    final loan = Loan(
      id: 'l1',
      itemId: 'i1',
      itemName: 'Data Structures Textbook',
      ownerId: 'u1',
      ownerName: 'Sennath',
      borrowerId: 'u2',
      borrowerName: 'Adikari',
      status: LoanStatus.active,
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusBadge(loan: loan),
        ),
      ),
    );

    expect(find.text('Overdue'), findsOneWidget);
  });

  testWidgets('LoanCard renders item name and borrower name and responds to tap',
      (WidgetTester tester) async {
    var tapped = false;
    final loan = Loan(
      id: 'l2',
      itemId: 'i2',
      itemName: 'USB-C Charger',
      ownerId: 'u1',
      ownerName: 'Sennath',
      borrowerId: 'u2',
      borrowerName: 'Pramuditha',
      status: LoanStatus.active,
      dueDate: DateTime.now().add(const Duration(days: 3)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoanCard(
            loan: loan,
            currentUserId: 'u1',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('USB-C Charger'), findsOneWidget);
    expect(find.text('Borrower: Pramuditha'), findsOneWidget);

    await tester.tap(find.byType(LoanCard));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
