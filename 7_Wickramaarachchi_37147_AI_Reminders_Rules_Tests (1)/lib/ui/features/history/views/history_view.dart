import 'package:flutter/material.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/loan.dart';
import '../../../core/loan_card.dart';
import '../../loan_detail/views/loan_detail_view.dart';

/// Page 6: Completed loan history for auditability and reference.
class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
    required this.returnedLoans,
    required this.currentUser,
  });

  final List<Loan> returnedLoans;
  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Completed Loan History')),
      body: returnedLoans.isEmpty
          ? const Center(child: Text('No completed loans yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: returnedLoans.length,
              itemBuilder: (context, index) {
                final loan = returnedLoans[index];
                return LoanCard(
                  loan: loan,
                  currentUserId: currentUser.uid,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LoanDetailView(
                        loan: loan,
                        currentUser: currentUser,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
