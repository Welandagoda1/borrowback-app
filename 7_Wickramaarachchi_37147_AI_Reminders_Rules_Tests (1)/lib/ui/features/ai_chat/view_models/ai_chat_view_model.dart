import 'package:flutter/foundation.dart';
import 'package:borrowback/data/services/ai_assistant_service.dart';
import 'package:borrowback/domain/models/loan.dart';

/// ViewModel managing conversation state for the BorrowBack AI Chatbot.
class AiChatViewModel extends ChangeNotifier {
  AiChatViewModel({
    required AiAssistantService aiService,
    required List<Loan> loans,
  })  : _aiService = aiService,
        _loans = loans {
    _messages.add(
      ChatMessage(
        text: 'Hi! I am BorrowBack AI. Ask me about your loans, lending '
            'checklists, or polite return reminders.',
        isUser: false,
      ),
    );
  }

  final AiAssistantService _aiService;
  final List<Loan> _loans;
  final List<ChatMessage> _messages = [];
  bool _isSending = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isSending) return;

    _messages.add(ChatMessage(text: trimmed, isUser: true));
    _isSending = true;
    notifyListeners();

    final reply = await _aiService.askAssistant(
      prompt: trimmed,
      loans: _loans,
    );

    _messages.add(ChatMessage(text: reply, isUser: false));
    _isSending = false;
    notifyListeners();
  }
}
