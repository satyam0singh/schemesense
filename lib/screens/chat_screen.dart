import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/chat_message_model.dart';
import '../services/chat_service.dart';
import '../widgets/chat_bubble.dart';
import '../constants/app_constants.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> scheme;
  final Map<String, dynamic>? userProfile;

  const ChatScreen({Key? key, required this.scheme, this.userProfile}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Add initial welcome message
    _messages.add(
      ChatMessage(
        id: DateTime.now().toString(),
        text: "Hello! I am your Scheme Assistant. How can I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          id: DateTime.now().toString(),
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final response = await ChatService.sendChatMessage(
        query: text,
        scheme: widget.scheme,
        userProfile: widget.userProfile,
      );

      setState(() {
        _isLoading = false;
        _messages.add(
          ChatMessage(
            id: DateTime.now().toString(),
            text: response['response'] ?? "I'm sorry, I couldn't understand that.",
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
        
        if (response['related_schemes'] != null && 
            response['related_schemes'] is List && 
            (response['related_schemes'] as List).isNotEmpty) {
          final List<dynamic> related = response['related_schemes'];
          _messages.add(
            ChatMessage(
              id: DateTime.now().toString(),
              text: "Suggested for you:",
              isUser: false,
              timestamp: DateTime.now(),
              // Store as a specialized message type or handle UI-side
              metadata: {"related": related}, 
            ),
          );
        }
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(
          ChatMessage(
            id: DateTime.now().toString(),
            text: "Connection Error: $e",
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Assistant"),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<String>(
              value: "EN",
              dropdownColor: AppColors.primary,
              underline: const SizedBox(),
              items: ["EN", "HI", "HING"].map((lang) {
                return DropdownMenuItem(
                  value: lang,
                  child: Text(lang, style: const TextStyle(color: Colors.white, fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                // Handle language change logic if needed, but the backend handles auto-detection.
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(
                  message: _messages[index],
                  flutterTts: _flutterTts,
                  onSuggestionTap: (msg) => _sendMessage(msg),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _buildChip("Am I eligible?"),
              _buildChip("How to apply?"),
              _buildChip("Documents required?"),
              _buildChip("Show me more schemes"),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey[200]!)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: _sendMessage,
                  decoration: const InputDecoration(
                    hintText: "Type your query here...",
                    border: InputBorder.none,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: AppColors.primary),
                onPressed: () => _sendMessage(_controller.text),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChip(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ActionChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: () => _sendMessage(label),
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}
