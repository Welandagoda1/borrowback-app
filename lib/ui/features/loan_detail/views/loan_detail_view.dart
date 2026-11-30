import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/extension_request.dart';
import 'package:borrowback/domain/models/loan.dart';
import 'package:borrowback/ui/core/app_theme.dart';
import 'package:borrowback/ui/core/status_badge.dart';
import '../../qr_handover/views/qr_handover_view.dart';
import '../view_models/loan_detail_view_model.dart';

/// Page 4: Detailed view of a loan with lifecycle progress, extensions, and mutual return.
class LoanDetailView extends StatelessWidget {
  const LoanDetailView({
    super.key,
    required this.loan,
    required this.currentUser,
  });

  final Loan loan;
  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => LoanDetailViewModel(
        loanRepository: ctx.read<LoanRepository>(),
        loanId: loan.id,
      ),
      child: _LoanDetailBody(loan: loan, currentUser: currentUser),
    );
  }
}

class _LoanDetailBody extends StatelessWidget {
  const _LoanDetailBody({required this.loan, required this.currentUser});

  final Loan loan;
  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoanDetailViewModel>();
    final isOwner = loan.ownerId == currentUser.uid;
    final isBorrower = loan.borrowerId == currentUser.uid;

    return Scaffold(
      appBar: AppBar(title: Text(loan.itemName)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                loan.itemName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            StatusBadge(loan: loan),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _LifecycleStepper(status: loan.status),
                        const Divider(height: 26),
                        _InfoRow(Icons.person_outline, 'Owner', loan.ownerName),
                        _InfoRow(
                          Icons.handshake_outlined,
                          'Borrower',
                          loan.borrowerName.isNotEmpty
                              ? loan.borrowerName
                              : 'Awaiting QR scan',
                        ),
                        _InfoRow(
                          Icons.event_outlined,
                          'Agreed Due Date',
                          DateFormat('EEE, dd MMM yyyy').format(loan.dueDate),
                        ),
                        if (loan.conditionNotes.isNotEmpty)
                          _InfoRow(
                            Icons.fact_check_outlined,
                            'Condition',
                            loan.conditionNotes,
                          ),
                        if (loan.returnedAt != null)
                          _InfoRow(
                            Icons.verified_outlined,
                            'Returned At',
                            DateFormat('dd MMM yyyy, hh:mm a')
                                .format(loan.returnedAt!),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (isOwner && loan.status == LoanStatus.pendingHandover)
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QrDisplayView(loan: loan),
                      ),
                    ),
                    icon: const Icon(Icons.qr_code_2),
                    label: const Text('Show Handover QR Code'),
                  ),
                if (isBorrower && loan.canRequestExtension) ...[
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: vm.isBusy
                        ? null
                        : () => _openExtensionDialog(context, vm),
                    icon: const Icon(Icons.update),
                    label: const Text('Request Due-Date Extension'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: vm.isBusy
                        ? null
                        : () async {
                            final ok = await vm.markBorrowerReturned();
                            if (ok && context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                    icon: const Icon(Icons.assignment_return_outlined),
                    label: const Text('Mark Item as Handed Back'),
                  ),
                ],
                if (isOwner && loan.status == LoanStatus.returnPending)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                    ),
                    onPressed: vm.isBusy
                        ? null
                        : () async {
                            final ok = await vm.confirmOwnerReceipt();
                            if (ok && context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('Confirm Item Receipt & Close Loan'),
                  ),
                if (vm.extensions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Extension Requests',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...vm.extensions.map(
                    (req) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.date_range_rounded,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        title: Text(
                          'Requested: ${DateFormat('dd MMM yyyy').format(req.requestedDueDate)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle:
                            Text('${req.reason}\nStatus: ${req.status.label}'),
                        isThreeLine: true,
                        trailing:
                            isOwner && req.status == ExtensionStatus.pending
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.check_circle,
                                            color: Colors.green),
                                        onPressed: () => vm.respondToExtension(
                                          request: req,
                                          approve: true,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.cancel,
                                            color: Colors.red),
                                        onPressed: () => vm.respondToExtension(
                                          request: req,
                                          approve: false,
                                        ),
                                      ),
                                    ],
                                  )
                                : null,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openExtensionDialog(
    BuildContext context,
    LoanDetailViewModel vm,
  ) async {
    final reasonController = TextEditingController();
    DateTime newDate = loan.dueDate.add(const Duration(days: 3));

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Request Extension'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Proposed Return Date'),
                subtitle: Text(DateFormat('dd MMM yyyy').format(newDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: newDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setDialogState(() => newDate = picked);
                  }
                },
              ),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(labelText: 'Reason'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Send Request'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true && reasonController.text.trim().isNotEmpty) {
      await vm.requestExtension(
        requesterId: currentUser.uid,
        newDueDate: newDate,
        reason: reasonController.text,
      );
    }
    reasonController.dispose();
  }
}

class _LifecycleStepper extends StatelessWidget {
  const _LifecycleStepper({required this.status});

  final LoanStatus status;

  @override
  Widget build(BuildContext context) {
    final stepIndex = switch (status) {
      LoanStatus.pendingHandover => 0,
      LoanStatus.active => 1,
      LoanStatus.returnPending => 2,
      LoanStatus.returned => 3,
    };

    const labels = ['QR Pending', 'Active', 'Handback', 'Closed'];
    return Row(
      children: List.generate(labels.length, (i) {
        final done = i <= stepIndex;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == 0
                          ? Colors.transparent
                          : (done
                              ? AppTheme.primaryColor
                              : Colors.grey.shade300),
                    ),
                  ),
                  CircleAvatar(
                    radius: 11,
                    backgroundColor:
                        done ? AppTheme.primaryColor : Colors.grey.shade300,
                    child: Icon(
                      done ? Icons.check : Icons.circle,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == labels.length - 1
                          ? Colors.transparent
                          : (i < stepIndex
                              ? AppTheme.primaryColor
                              : Colors.grey.shade300),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                labels[i],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: done ? FontWeight.w600 : FontWeight.normal,
                  color: done ? AppTheme.primaryColor : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade500),
          const SizedBox(width: 8),
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
