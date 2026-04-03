import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/chat_message_model.dart';
import '../constants/app_constants.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final FlutterTts flutterTts;
  final Function(String)? onSuggestionTap; // NEW: Callback for suggestions

  const ChatBubble({
    Key? key,
    required this.message,
    required this.flutterTts,
    this.onSuggestionTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: message.isUser ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 0),
            bottomRight: Radius.circular(message.isUser ? 0 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: message.isUser ? Colors.white : AppColors.navy,
                fontSize: 14,
              ),
            ),
            if (!message.isUser) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 20, color: AppColors.primary),
                    onPressed: () => flutterTts.speak(message.text),
                  ),
                ],
              ),
              if (message.metadata != null && message.metadata!['related'] != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: (message.metadata!['related'] as List).map((scheme) {
                    final String name = scheme is Map ? (scheme['scheme_name'] ?? 'Scheme') : scheme.toString();
                    return ActionChip(
                      label: Text(name, style: const TextStyle(fontSize: 11, color: AppColors.primary)),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.primary, width: 0.5),
                      onPressed: () => onSuggestionTap?.call("Tell me more about $name"),
                    );
                  }).toList(),
                ),
              ],
              if (message.actionButtons != null && message.actionButtons!.isNotEmpty)
                ...message.actionButtons!.map((btn) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: ElevatedButton(
                      onPressed: () {
                        if (btn['url'] != null) {
                          launchUrl(Uri.parse(btn['url']), mode: LaunchMode.externalApplication);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: Text(btn['label'] ?? 'Link'),
                    ),
                  );
                }).toList(),
            ],
          ],
        ),
      ),
    );
  }
}
