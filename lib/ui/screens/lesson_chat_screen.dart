import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/models/student_profile.dart';
import '../../core/services/ai_service.dart';

class LessonChatScreen extends StatefulWidget {
  final StudentProfile student;
  final String topic;

  const LessonChatScreen({super.key, required this.student, required this.topic});

  @override
  State<LessonChatScreen> createState() => _LessonChatScreenState();
}

class _LessonChatScreenState extends State<LessonChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final AiService _aiService = AiService();
  late final ChatSession _chatSession;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize the session with our Toddler-Logic model
    _chatSession = _aiService.startTutorSession(widget.topic);
    
    // Automatically trigger the first lesson message
    _triggerFirstLessonMessage();
  }

  Future<void> _triggerFirstLessonMessage() async {
    setState(() => _isLoading = true);
    try {
      // We send a hidden prompt to kick off the teaching lead
      final response = await _chatSession.sendMessage(
        Content.text("Hi! I'm ready to learn. Can you start the lesson on ${widget.topic}?")
      );
      setState(() {
        _messages.add({"sender": "AI", "text": response.text ?? "Let's start!"});
      });
    } catch (e) {
      debugPrint("INIT ERROR: $e");
      setState(() {
        _messages.add({"sender": "AI", "text": "Error starting lesson: $e"});
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage([String? quickText]) async {
    final studentText = quickText ?? _textController.text.trim();
    if (studentText.isEmpty) return;

    setState(() {
      _messages.add({"sender": "Student", "text": studentText});
      _isLoading = true;
    });
    _textController.clear();

    try {
      final response = await _chatSession.sendMessage(Content.text(studentText));
      setState(() {
        _messages.add({"sender": "AI", "text": response.text ?? "..."});
      });
    } catch (e) {
      debugPrint("GEMINI ERROR: $e");
      setState(() {
        _messages.add({"sender": "AI", "text": "Connection issue. Try again."});
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(widget.topic, style: const TextStyle(color: Colors.white)),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg["text"]!, msg["sender"] == "AI");
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: LinearProgressIndicator(
                backgroundColor: Colors.transparent, 
                color: Colors.blueAccent
              ),
            ),
          _buildQuickReplies(), // Added for toddler-friendly interaction
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildQuickReplies() {
    // These help toddlers interact without typing
    final suggestions = ["Yes!", "Tell me more!", "Cool!", "I don't know"];
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: suggestions.map((text) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ActionChip(
            backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
            label: Text(text, style: const TextStyle(color: Colors.blueAccent)),
            onPressed: () => _sendMessage(text),
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Type a message...",
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24), 
                  borderSide: BorderSide.none
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: Colors.blueAccent,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: () => _sendMessage(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isAI) {
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8
        ),
        decoration: BoxDecoration(
          color: isAI 
              ? Colors.white.withValues(alpha: 0.1) 
              : Colors.blueAccent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isAI ? 0 : 16),
            bottomRight: Radius.circular(isAI ? 16 : 0),
          ),
        ),
        child: Text(
          text, 
          style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4)
        ),
      ),
    );
  }
}