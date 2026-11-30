import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/loan.dart';

/// Page 3A: Owner displays this QR code for the borrower to scan and confirm handover.
class QrDisplayView extends StatelessWidget {
  const QrDisplayView({super.key, required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Handover QR Code')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                loan.itemName,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Due: ${DateFormat('dd MMM yyyy').format(loan.dueDate)}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: loan.id,
                  version: QrVersions.auto,
                  size: 220,
                ),
              ),
              const SizedBox(height: 20),
              SelectableText(
                'Loan Code: ${loan.id}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
              const SizedBox(height: 12),
              const Text(
                'Ask the borrower to scan this QR code in BorrowBack to confirm the handover.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page 3B: Borrower scans the owner's QR code to link and confirm the loan.
class QrScanView extends StatefulWidget {
  const QrScanView({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  State<QrScanView> createState() => _QrScanViewState();
}

class _QrScanViewState extends State<QrScanView> {
  final _manualCodeController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _manualCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleLoanCode(String loanId) async {
    if (_isProcessing || loanId.trim().isEmpty) return;
    setState(() => _isProcessing = true);

    try {
      final repo = context.read<LoanRepository>();
      final loan = await repo.getLoan(loanId.trim());
      if (loan == null) {
        _showMessage('Loan not found.');
        return;
      }
      if (loan.ownerId == widget.currentUser.uid) {
        _showMessage('You cannot borrow your own item.');
        return;
      }
      if (loan.status != LoanStatus.pendingHandover) {
        _showMessage('This loan has already been claimed.');
        return;
      }

      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirm Handover'),
          content: Text(
            'Borrow "${loan.itemName}" from ${loan.ownerName}?\n'
            'Agreed Return Date: ${DateFormat('dd MMM yyyy').format(loan.dueDate)}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await repo.claimLoanViaQr(
          loanId: loan.id,
          borrowerId: widget.currentUser.uid,
          borrowerName: widget.currentUser.name,
        );
        if (mounted) {
          _showMessage('Handover confirmed!');
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      _showMessage('Error: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Handover QR')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: MobileScanner(
              onDetect: (capture) {
                final barcode = capture.barcodes.firstOrNull;
                if (barcode?.rawValue != null) {
                  _handleLoanCode(barcode!.rawValue!);
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _manualCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Or enter Loan Code manually',
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () => _handleLoanCode(_manualCodeController.text),
                  child: const Text('Confirm Loan Code'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
