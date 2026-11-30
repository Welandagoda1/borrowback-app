import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:borrowback/data/services/notification_service.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/loan.dart';
import '../../../core/status_badge.dart';
import '../../loan_detail/views/loan_detail_view.dart';

/// Page 5: Upcoming and overdue loan reminders with notification scheduling.
class RemindersView extends StatelessWidget {
  const RemindersView({
    super.key,
    required this.loans,
    required this.currentUser,
  });

  final List<Loan> loans;
  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Due-Date Reminders')),
      body: loans.isEmpty
          ? const Center(
              child: Text('No upcoming or overdue loans.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: loans.length,
              itemBuilder: (context, index) {
                final loan = loans[index];
                final days = loan.daysRemaining();
                final subtitle = loan.isOverdue()
                    ? 'Overdue by ${days.abs()} day(s)'
                    : 'Due ${DateFormat('dd MMM yyyy').format(loan.dueDate)} ($days day(s) left)';

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(
                      loan.isOverdue()
                          ? Icons.warning_amber_rounded
                          : Icons.notifications_active_outlined,
                      color: loan.isOverdue() ? Colors.red : Colors.blue,
                    ),
                    title: Text(loan.itemName),
                    subtitle: Text(subtitle),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusBadge(loan: loan),
                        IconButton(
                          tooltip: 'Schedule Reminder',
                          icon: const Icon(Icons.alarm_add),
                          onPressed: () async {
                            await context
                                .read<NotificationService>()
                                .scheduleDueReminder(
                                  notificationId: loan.id.hashCode,
                                  itemName: loan.itemName,
                                  dueDate: loan.dueDate,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Reminder scheduled for ${loan.itemName}.'),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LoanDetailView(
                          loan: loan,
                          currentUser: currentUser,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
