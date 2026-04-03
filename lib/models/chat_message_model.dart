class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<Map<String, dynamic>>? actionButtons; // e.g. [{"label": "Apply Now", "url": "..."}]
  final Map<String, dynamic>? metadata; // NEW: Suggested schemes etc.

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionButtons,
    this.metadata,
  });
}
