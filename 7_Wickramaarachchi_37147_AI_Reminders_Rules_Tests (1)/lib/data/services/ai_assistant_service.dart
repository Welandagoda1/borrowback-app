import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:borrowback/domain/models/loan.dart';

/// Represents a single message in the BorrowBack AI Assistant chat.
class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final String text;
  final bool isUser;
  final DateTime timestamp;
}

/// AI Assistant service powered by Gemini API with a safe offline fallback.
class AiAssistantService {
  AiAssistantService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ??
            const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  final http.Client _client;
  final String _apiKey;

  static const String _model = 'gemini-2.5-flash';

  /// Sends [prompt] along with the user's current [loans] context to Gemini.
  Future<String> askAssistant({
    required String prompt,
    required List<Loan> loans,
  }) async {
    if (_apiKey.trim().isEmpty) {
      return _offlineFallback(prompt, loans);
    }

    final loanSummary = _buildLoanContext(loans);
    final systemPrompt =
        'You are BorrowBack AI, a helpful assistant inside a university student '
        'item-lending app. Help with lending checklists, fair return dates, '
        'polite reminder/extension messages, and summarizing the user\'s loans. '
        'Keep answers concise and practical.\n\n'
        'Current user loans:\n$loanSummary';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
    );

    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {'text': systemPrompt}
            ]
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt}
              ]
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'] as Map<String, dynamic>?;
          final parts = content?['parts'] as List<dynamic>?;
          if (parts != null && parts.isNotEmpty) {
            return (parts[0]['text'] as String?)?.trim() ??
                _offlineFallback(prompt, loans);
          }
        }
      }
      return _offlineFallback(prompt, loans);
    } catch (_) {
      return _offlineFallback(prompt, loans);
    }
  }

  String _buildLoanContext(List<Loan> loans) {
    if (loans.isEmpty) return 'No active or past loans recorded.';
    return loans
        .take(15)
        .map((l) =>
            '- ${l.itemName} | Status: ${l.status.label} | Overdue: ${l.isOverdue()} | Due: ${l.dueDate.toIso8601String().split('T').first}')
        .join('\n');
  }

  String _offlineFallback(String prompt, List<Loan> loans) {
    final lower = prompt.toLowerCase();
    final overdue = loans.where((l) => l.isOverdue()).toList();
    final active = loans.where((l) => l.status == LoanStatus.active).toList();

    if (lower.contains('overdue') || lower.contains('summary')) {
      return 'You currently have ${active.length} active loan(s) and '
          '${overdue.length} overdue item(s). '
          '${overdue.isNotEmpty ? "Overdue: ${overdue.map((e) => e.itemName).join(', ')}." : "Everything is on schedule!"}';
    }
    if (lower.contains('checklist') || lower.contains('condition')) {
      return 'Recommended Lending Checklist:\n'
          '1. Take a clear photo of the item before handover.\n'
          '2. Note existing scratches, accessories (e.g., cover/cable), or battery level.\n'
          '3. Agree on a realistic return date and scan the QR code together.';
    }
    if (lower.contains('reminder') || lower.contains('message')) {
      return 'Polite Reminder Draft:\n'
          '"Hey! Just a quick reminder about the item due soon on BorrowBack. '
          'Let me know if you need an extension or when we can meet for the handover!"';
    }
    return 'BorrowBack AI is ready! Ask me to summarize your overdue items, '
        'suggest a condition checklist before lending, or draft a polite return reminder. '
        '(Tip: Pass --dart-define=GEMINI_API_KEY=YOUR_KEY to enable live Gemini responses.)';
  }
}
