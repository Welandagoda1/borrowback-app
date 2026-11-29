import 'package:flutter/material.dart';
import 'package:borrowback/domain/models/loan.dart';
import 'app_theme.dart';

/// Displays a color-coded status pill for a [Loan].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _resolveStyle();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  (String, Color) _resolveStyle() {
    if (loan.isOverdue()) {
      return ('Overdue', AppTheme.overdueColor);
    }
    switch (loan.status) {
      case LoanStatus.pendingHandover:
        return (loan.status.label, AppTheme.warningColor);
      case LoanStatus.active:
        return (loan.status.label, AppTheme.primaryColor);
      case LoanStatus.returnPending:
        return (loan.status.label, Colors.deepPurple);
      case LoanStatus.returned:
        return (loan.status.label, AppTheme.successColor);
    }
  }
}
