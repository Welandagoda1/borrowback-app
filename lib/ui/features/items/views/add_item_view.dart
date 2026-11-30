import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:borrowback/data/repositories/item_repository.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/data/services/notification_service.dart';
import 'package:borrowback/data/services/storage_service.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/ui/core/app_theme.dart';
import '../../qr_handover/views/qr_handover_view.dart';
import '../view_models/add_item_view_model.dart';

/// Page 2: Form to record a new lent item with photo, condition notes, and due date.
class AddItemView extends StatefulWidget {
  const AddItemView({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  State<AddItemView> createState() => _AddItemViewState();
}

class _AddItemViewState extends State<AddItemView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _conditionController = TextEditingController();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  File? _photoFile;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _conditionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 75);
    if (picked != null && mounted) {
      setState(() => _photoFile = File(picked.path));
    }
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => AddItemViewModel(
        itemRepository: ctx.read<ItemRepository>(),
        loanRepository: ctx.read<LoanRepository>(),
        storageService: ctx.read<StorageService>(),
        notificationService: ctx.read<NotificationService>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Lend an Item')),
        body: Consumer<AddItemViewModel>(
          builder: (context, vm, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () => _pickImage(ImageSource.camera),
                                  child: Container(
                                    height: 165,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: AppTheme.surfaceTint,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppTheme.primaryColor
                                            .withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: _photoFile != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Image.file(
                                              _photoFile!,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.primaryColor
                                                      .withValues(alpha: 0.1),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.camera_alt_rounded,
                                                  size: 32,
                                                  color: AppTheme.primaryColor,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              const Text(
                                                'Tap to capture item photo',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                'Helps verify item condition',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton.icon(
                                  onPressed: () =>
                                      _pickImage(ImageSource.gallery),
                                  icon:
                                      const Icon(Icons.photo_library_outlined),
                                  label: const Text('Choose from Gallery'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Item Details',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Item Name (e.g. Scientific Calculator)',
                                    prefixIcon:
                                        Icon(Icons.inventory_2_outlined),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Item name is required'
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _descController,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    labelText: 'Description',
                                    prefixIcon: Icon(Icons.notes_rounded),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _conditionController,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Condition Notes (e.g. Minor scratch on lid)',
                                    prefixIcon: Icon(Icons.fact_check_outlined),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Card(
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            title: const Text(
                              'Agreed Return Date',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              DateFormat('EEE, dd MMM yyyy').format(_dueDate),
                            ),
                            trailing: const Icon(Icons.edit_calendar_outlined),
                            onTap: _pickDueDate,
                          ),
                        ),
                        if (vm.error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            vm.error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                        const SizedBox(height: 22),
                        ElevatedButton.icon(
                          onPressed: vm.isSubmitting
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  final loan =
                                      await vm.createItemAndPendingLoan(
                                    owner: widget.currentUser,
                                    name: _nameController.text,
                                    description: _descController.text,
                                    conditionNotes: _conditionController.text,
                                    dueDate: _dueDate,
                                    photoFile: _photoFile,
                                  );
                                  if (loan != null && context.mounted) {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            QrDisplayView(loan: loan),
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: vm.isSubmitting
                              ? const Text('Creating...')
                              : const Text('Create & Show Handover QR'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
