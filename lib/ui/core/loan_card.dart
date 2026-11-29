import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/models/loan.dart';
import 'app_theme.dart';
import 'status_badge.dart';

/// Reusable card summarizing a single [Loan] in lists and grids.
class LoanCard extends StatelessWidget {
  const LoanCard({
    super.key,
    required this.loan,
    required this.currentUserId,
    required this.onTap,
  });

  final Loan loan;
  final String currentUserId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOwner = loan.ownerId == currentUserId;
    final counterparty = isOwner
        ? (loan.borrowerName.isNotEmpty
            ? 'Borrower: ${loan.borrowerName}'
            : 'Awaiting QR scan')
        : 'Owner: ${loan.ownerName}';
    final dueText = DateFormat('dd MMM yyyy').format(loan.dueDate);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _ItemThumbnail(
                photoUrl: loan.itemPhotoUrl,
                isOwner: isOwner,
                isOverdue: loan.isOverdue(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            loan.itemName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(loan: loan),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          isOwner
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 14,
                          color: isOwner
                              ? AppTheme.primaryColor
                              : AppTheme.secondaryColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            counterparty,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: loan.isOverdue()
                              ? AppTheme.overdueColor
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          loan.status == LoanStatus.returned &&
                                  loan.returnedAt != null
                              ? 'Returned ${DateFormat('dd MMM yyyy').format(loan.returnedAt!)}'
                              : 'Due $dueText',
                          style: TextStyle(
                            color: loan.isOverdue()
                                ? AppTheme.overdueColor
                                : Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight: loan.isOverdue()
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemThumbnail extends StatelessWidget {
  const _ItemThumbnail({
    required this.photoUrl,
    required this.isOwner,
    required this.isOverdue,
  });

  final String photoUrl;
  final bool isOwner;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final bgColor = isOverdue
        ? AppTheme.overdueColor.withValues(alpha: 0.1)
        : (isOwner
            ? AppTheme.primaryColor.withValues(alpha: 0.1)
            : AppTheme.secondaryColor.withValues(alpha: 0.1));
    final iconColor = isOverdue
        ? AppTheme.overdueColor
        : (isOwner ? AppTheme.primaryColor : AppTheme.secondaryColor);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 56,
        height: 56,
        color: bgColor,
        child: photoUrl.isNotEmpty
            ? Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.inventory_2_rounded, color: iconColor),
              )
            : Icon(Icons.inventory_2_rounded, color: iconColor, size: 26),
      ),
    );
  }
}
