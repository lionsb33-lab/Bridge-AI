/*
======================================================================
📄 FILE: lib/ui/screens/ai_chat_screen.dart
🎯 PURPOSE: The core AI Tutor interface.
🧩 KEY COMPONENTS: 
   - 4 Learning Mode selectors (Class, Revision, Class Exam, National Exam)
   - Dynamic Chat Bubbles (User vs AI)
   - Typing indicator simulation
   - Zen/Nordic Soothing Aesthetic
======================================================================
*/

import 'package:flutter/material.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _selectedMode = 'Class Mode';
  bool _isTyping = false;

  // The 4 Core Modes from our Architecture Blueprint
  final List<Map<String, dynamic>> _learningModes = [
    {"name": "Class Mode", "icon": Icons.school_rounded, "color": const Color(0xFF86A3B8)},
    {"name": "Revision", "icon": Icons.menu_book_rounded, "color": const Color(0xFF8EAC9A)},
    {"name": "Class Exam", "icon": Icons.quiz_rounded, "color": const Color(0xFFD4A38C)},
    {"name": "National Exam", "icon": Icons.account_balance_rounded, "color": const Color(0xFFC48B8B)},
  ];

  // Dummy chat history (We will connect this to Supabase later)
  final List<Map<String, dynamic>> _messages = [
    {
      "isUser": false,
      "text": "Hello! I am Bridge AI. I see you are in Class Mode for Primary 1. What would you like to learn today?"
    }
  ];

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userText = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add({"isUser": true, "text": userText});
      _isTyping = true;
    });

    _scrollToBottom();

    // Simulate AI thinking delay (This is where our Cache/API logic will go)
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add({
          "isUser": false,
          "text": "That is a great question! Let's look at it using our $_selectedMode rules..."
        });
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- HEADER & MODE SELECTOR ---
        Container(
          padding: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Bridge AI Tutor 🤖",
                style: TextStyle(color: Color(0xFF3A3631), fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Select a learning mode to set my teaching style.",
                style: TextStyle(color: Color(0xFF7C766C), fontSize: 16),
              ),
              const SizedBox(height: 24),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _learningModes.map((mode) => _buildModeChip(mode)).toList(),
                ),
              ),
            ],
          ),
        ),

        // --- CHAT MESSAGES AREA ---
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(vertical: 24),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _messages.length && _isTyping) {
                return _buildTypingIndicator();
              }
              final msg = _messages[index];
              return _buildChatBubble(msg['text'], msg['isUser']);
            },
          ),
        ),

        // --- BOTTOM INPUT FIELD ---
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFDFD7C7)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, -4))
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  style: const TextStyle(color: Color(0xFF3A3631), fontSize: 16),
                  decoration: const InputDecoration(
                    hintText: "Ask your tutor anything...",
                    hintStyle: TextStyle(color: Color(0xFFB8B2A7)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF607C6E), // Matcha Green
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  onPressed: _sendMessage,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  // --- REUSABLE WIDGETS ---

  Widget _buildModeChip(Map<String, dynamic> mode) {
    final isSelected = _selectedMode == mode['name'];
    final activeColor = mode['color'] as Color;

    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: InkWell(
        onTap: () => setState(() => _selectedMode = mode['name']),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.15) : Colors.white,
            border: Border.all(color: isSelected ? activeColor : const Color(0xFFDFD7C7)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(mode['icon'], color: isSelected ? activeColor : const Color(0xFFB8B2A7), size: 20),
              const SizedBox(width: 8),
              Text(
                mode['name'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? activeColor : const Color(0xFF7C766C),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.5), // Limits bubble width
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF3A3631) : Colors.white, // Dark gray for user, white for AI
          border: isUser ? null : Border.all(color: const Color(0xFFDFD7C7)),
          borderRadius: BorderRadius.circular(20).copyWith(
            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(20),
            bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(0),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: isUser ? Colors.white : const Color(0xFF3A3631),
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFDFD7C7)),
          borderRadius: BorderRadius.circular(20).copyWith(bottomLeft: const Radius.circular(0)),
        ),
        child: const Text(
          "Thinking...",
          style: TextStyle(color: Color(0xFFB8B2A7), fontStyle: FontStyle.italic),
        ),
      ),
    );
  }
}