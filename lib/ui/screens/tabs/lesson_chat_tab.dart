import 'dart:convert'; // Added for the JSON Interceptor
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../../core/models/student_profile.dart';
import '../../../../../core/services/ai_service.dart';

class LessonChatTab extends StatefulWidget {
  final StudentProfile student;
  final String topic;
  final String gradeLevel;
  final String cambridgeEnquiryGoal;
  final List<String>? vocabulary; 

  const LessonChatTab({
    super.key, 
    required this.student, 
    required this.topic,
    required this.gradeLevel,
    required this.cambridgeEnquiryGoal,
    this.vocabulary, 
  });

  @override
  State<LessonChatTab> createState() => _LessonChatTabState();
}

class _LessonChatTabState extends State<LessonChatTab> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController(); // Auto-scroller added!
  final List<Map<String, String>> _messages = [];
  final AiService _aiService = AiService();
  late final ChatSession _chatSession;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _chatSession = _aiService.startTutorSession(
      topic: widget.topic,
      gradeLevel: widget.gradeLevel,
      cambridgeGoal: widget.cambridgeEnquiryGoal,
      vocabulary: widget.vocabulary, 
    );
    
    _triggerFirstLessonMessage();
  }

  // --- PLUGGING THE MEMORY LEAK ---
  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- THE AUTO-SCROLLER ---
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // --- THE JSON INTERCEPTOR ---
  // Catches the Architect's JSON and turns it into readable text. 
  // If the AI just says "Good job!", it ignores the JSON logic and passes it through.
  String _formatAiResponse(String rawText) {
    try {
      final data = jsonDecode(rawText);
      final title = data['lesson_title'] ?? '';
      final hook = data['the_hook'] ?? '';
      
      // Join the array of lecture points with double spaces
      final points = (data['core_lecture_points'] as List<dynamic>?)?.join('\n\n') ?? '';
      final experiment = data['thought_experiment'] ?? '';

      return "🎓 **$title**\n\n$hook\n\n$points\n\n🤔 **Thought Experiment:**\n$experiment";
    } catch (e) {
      // If it fails to parse, it means the AI sent a normal conversational chat message!
      return rawText;
    }
  }

  Future<void> _triggerFirstLessonMessage() async {
    setState(() => _isLoading = true);
    
    final vocabList = widget.vocabulary?.join(", ") ?? "relevant local examples";

    try {
      final response = await _chatSession.sendMessage(
        Content.text(
          "Hi! I'm ready to learn. Start the lesson on ${widget.topic} for my ${widget.gradeLevel} class. "
          "Please make sure to teach these specific terms: $vocabList. "
          "Our global goal is: ${widget.cambridgeEnquiryGoal}."
        )
      );
      
      setState(() {
        _messages.add({"sender": "AI", "text": _formatAiResponse(response.text ?? "Let's start! ✨")});
      });
      _scrollToBottom(); // Scroll down after loading
    } catch (e) {
      debugPrint("INIT ERROR: $e");
      setState(() {
        _messages.add({"sender": "AI", "text": "Oops! My magic wand is charging. Try again? 🪄"});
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
    _scrollToBottom(); // Scroll down immediately when student sends

    try {
      final response = await _chatSession.sendMessage(Content.text(studentText));
      setState(() {
        _messages.add({"sender": "AI", "text": _formatAiResponse(response.text ?? "...")});
      });
      _scrollToBottom(); // Scroll down when AI replies
    } catch (e) {
      debugPrint("GEMINI ERROR: $e");
      setState(() {
        _messages.add({"sender": "AI", "text": "I lost my connection! Can you say that again? 🎈"});
      });
      _scrollToBottom();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController, // Connected the scroller!
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              return _buildChatBubble(msg["text"]!, msg["sender"] == "AI");
            },
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              width: 40,
              child: LinearProgressIndicator(
                backgroundColor: Colors.transparent, 
                color: Colors.blueAccent,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
        _buildQuickReplies(),
        _buildInputArea(),
      ],
    );
  }

  Widget _buildQuickReplies() {
    final suggestions = ["Yes! 🌟", "Tell me more!", "Cool! 😎", "I don't know 🧐"];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: suggestions.map((text) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ActionChip(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
            side: BorderSide(color: Colors.blueAccent.withValues(alpha: 0.3)),
            label: Text(text, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600)),
            onPressed: () => _sendMessage(text),
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
                hintText: "Talk to your tutor...",
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30), 
                  borderSide: BorderSide.none
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blueAccent,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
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
          maxWidth: MediaQuery.of(context).size.width * 0.75
        ),
        decoration: BoxDecoration(
          color: isAI 
              ? const Color(0xFF334155)
              : Colors.blueAccent.withValues(alpha: 0.8),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isAI ? 0 : 20),
            bottomRight: Radius.circular(isAI ? 20 : 0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ]
        ),
        // Note: Using standard Text here. If the AI uses heavy markdown (like **bold**), 
        // you might want to wrap this in a flutter_markdown widget later!
        child: Text(
          text, 
          style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)
        ),
      ),
    );
  }
}