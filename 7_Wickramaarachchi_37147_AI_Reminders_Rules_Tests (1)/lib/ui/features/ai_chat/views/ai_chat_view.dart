import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:borrowback/data/services/ai_assistant_service.dart';
import 'package:borrowback/domain/models/loan.dart';
import 'package:borrowback/ui/core/app_theme.dart';
import '../view_models/ai_chat_view_model.dart';

/// Page 8: AI Chatbot Assistant for loan summaries, checklists, and reminders.
class AiChatView extends StatelessWidget {
  const AiChatView({super.key, required this.loans});

  final List<Loan> loans;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => AiChatViewModel(
        aiService: ctx.read<AiAssistantService>(),
        loans: loans,
      ),
      child: const _AiChatBody(),
    );
  }
}

class _AiChatBody extends StatefulWidget {
  const _AiChatBody();

  @override
  State<_AiChatBody> createState() => _AiChatBodyState();
}

class _AiChatBodyState extends State<_AiChatBody> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(AiChatViewModel vm, [String? preset]) {
    final text = preset ?? _controller.text;
    if (text.trim().isEmpty) return;
    if (preset == null) _controller.clear();
    vm.sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AiChatViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
              child: const Icon(
                Icons.smart_toy_rounded,
                size: 18,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 10),
            const Text('BorrowBack AI'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                      label: const Text('Summarize overdue'),
                      onPressed: () => _send(vm, 'Summarize my overdue items'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.checklist_rounded, size: 16),
                      label: const Text('Lending checklist'),
                      onPressed: () =>
                          _send(vm, 'Give me a lending condition checklist'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.message_outlined, size: 16),
                      label: const Text('Draft reminder'),
                      onPressed: () =>
                          _send(vm, 'Draft a polite return reminder message'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: vm.messages.length,
                  itemBuilder: (context, index) {
                    final msg = vm.messages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        mainAxisAlignment: msg.isUser
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (!msg.isUser) ...[
                            CircleAvatar(
                              radius: 14,
                              backgroundColor:
                                  AppTheme.primaryColor.withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.smart_toy_rounded,
                                size: 15,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              constraints: const BoxConstraints(maxWidth: 340),
                              decoration: BoxDecoration(
                                color: msg.isUser
                                    ? AppTheme.primaryColor
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: msg.isUser
                                    ? null
                                    : Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: msg.isUser
                                      ? Colors.white
                                      : Colors.black87,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (vm.isSending)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: LinearProgressIndicator(),
                ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Ask BorrowBack AI...',
                          ),
                          onSubmitted: (_) => _send(vm),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: vm.isSending ? null : () => _send(vm),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
