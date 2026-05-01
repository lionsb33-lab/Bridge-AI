/*
======================================================================
📄 FILE: lib/ui/widgets/ai_chat_panel.dart
🎯 PURPOSE: The floating slide-out AI Copilot.
======================================================================
*/

import 'package:flutter/material.dart';

class AIChatPanel extends StatefulWidget {
  final VoidCallback onClose; // Allows the dashboard to close this panel

  const AIChatPanel({super.key, required this.onClose});

  @override
  State<AIChatPanel> createState() => _AIChatPanelState();
}

class _AIChatPanelState extends State<AIChatPanel> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedMode = 'Class Mode';
  bool _isTyping = false;

  final List<Map<String, dynamic>> _messages = [
    {"isUser": false, "text": "Hello! I am Bridge AI. What would you like to learn today?"}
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
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add({"isUser": false, "text": "Let's look at that using $_selectedMode rules..."});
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
  Widget build(BuildContext context) {
    return Container(
      width: 450, // Fixed width for the side panel
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 30, offset: const Offset(-5, 0))
        ],
      ),
      child: Column(
        children: [
          // --- HEADER & CLOSE BUTTON ---
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.05)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Text("Bridge AI ", style: TextStyle(color: Color(0xFF3A3631), fontSize: 24, fontWeight: FontWeight.bold)),
                    Text("🤖", style: TextStyle(fontSize: 24)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF8A795D)),
                  onPressed: widget.onClose, // Closes the panel
                )
              ],
            ),
          ),

          // --- MODE SELECTOR (Dropdown for space saving) ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDFD7C7)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedMode,
                  icon: const Icon(Icons.tune_rounded, color: Color(0xFF8A795D)),
                  style: const TextStyle(color: Color(0xFF607C6E), fontWeight: FontWeight.bold),
                  items: ['Class Mode', 'Revision', 'Class Exam', 'National Exam'].map((String mode) {
                    return DropdownMenuItem<String>(value: mode, child: Text(mode));
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) setState(() => _selectedMode = newValue);
                  },
                ),
              ),
            ),
          ),

          // --- CHAT MESSAGES ---
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) return _buildTypingIndicator();
                final msg = _messages[index];
                return _buildChatBubble(msg['text'], msg['isUser']);
              },
            ),
          ),

          // --- INPUT FIELD ---
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.black.withValues(alpha: 0.05)))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: "Ask Bridge AI...",
                      hintStyle: const TextStyle(color: Color(0xFFB8B2A7)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: const Color(0xFFF2F0E9),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: const Color(0xFF607C6E),
                  radius: 24,
                  child: IconButton(icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20), onPressed: _sendMessage),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF3A3631) : Colors.white,
          border: isUser ? null : Border.all(color: const Color(0xFFDFD7C7)),
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(0),
          ),
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(fontSize: 15, height: 1.4, color: isUser ? Colors.white : const Color(0xFF3A3631))),
            // 🛠️ PHASE 5 TTS PLACEHOLDER: The Speaker Icon
            if (!isUser) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () {}, // We will wire up flutter_tts here later
                child: const Icon(Icons.volume_up_rounded, size: 16, color: Color(0xFF8A795D)),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFDFD7C7)), borderRadius: BorderRadius.circular(16).copyWith(bottomLeft: const Radius.circular(0))),
        child: const Text("Thinking...", style: TextStyle(color: Color(0xFFB8B2A7), fontStyle: FontStyle.italic)),
      ),
    );
  }
}