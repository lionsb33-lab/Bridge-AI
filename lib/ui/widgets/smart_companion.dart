/*
======================================================================
📄 FILE: lib/ui/widgets/smart_companion.dart
🎯 PURPOSE: The omnipresent AI Companion with Chat & Voice.
🧩 KEY COMPONENTS: 
   - 🛠️ BUG FIX: Welcome message is now fully dynamic and context-aware.
   - Removed anti-pattern state mutation in the build method.
   - flutter_tts integration for text-to-speech.
======================================================================
*/

import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:provider/provider.dart'; 
import 'package:flutter_tts/flutter_tts.dart'; 
import '../../core/providers/context_manager.dart'; 

class SmartCompanion extends StatefulWidget {
  final GlobalKey? showcaseKey; 

  const SmartCompanion({super.key, this.showcaseKey});

  @override
  State<SmartCompanion> createState() => _SmartCompanionState();
}

class _SmartCompanionState extends State<SmartCompanion> {
  // --- DRAG & UI STATE ---
  double _xOffset = 300; 
  double _yOffset = 600; 
  bool _isExpanded = false; 
  
  // --- CHAT & VOICE ENGINE STATE ---
  final FlutterTts _flutterTts = FlutterTts(); 
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isSpeaking = false; 

  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US"); 
    await _flutterTts.setSpeechRate(0.5); 
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() => setState(() => _isSpeaking = true));
    _flutterTts.setCompletionHandler(() => setState(() => _isSpeaking = false));
    _flutterTts.setErrorHandler((msg) => setState(() => _isSpeaking = false));
  }

  Future<void> _speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
    } else {
      await _flutterTts.speak(text);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isExpanded && _messages.isEmpty) {
      final size = MediaQuery.of(context).size;
      _xOffset = size.width - 380; 
      _yOffset = size.height - 150;
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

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
      final aiResponse = "That's a great question about $userText! Let's break it down together.";
      setState(() {
        _isTyping = false;
        _messages.add({"isUser": false, "text": aiResponse});
      });
      _scrollToBottom();
      _speak(aiResponse); 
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
    final contextBrain = Provider.of<ContextManager>(context);

    Widget companionBody = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: _isExpanded ? 400 : null,
      height: _isExpanded ? 600 : null,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_isExpanded ? 24 : 30),
        boxShadow: [
          BoxShadow(color: const Color(0xFF7B9A8B).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))
        ],
        border: Border.all(color: const Color(0xFFDFD7C7)),
      ),
      child: _isExpanded ? _buildExpandedChat(contextBrain) : _buildCollapsedBubble(contextBrain.proactiveHint),
    );

    if (widget.showcaseKey != null) {
      companionBody = Showcase(
        key: widget.showcaseKey!,
        description: "I am your AI Tutor! Tap me anytime you need help.",
        child: companionBody,
      );
    }

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      left: _xOffset,
      top: _yOffset,
      child: GestureDetector(
        onPanUpdate: (details) {
          if (!_isExpanded) {
            setState(() {
              _xOffset += details.delta.dx;
              _yOffset += details.delta.dy;
            });
          }
        },
        child: companionBody,
      ),
    );
  }

  Widget _buildCollapsedBubble(String dynamicHint) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 12, bottom: 12),
          child: Text(
            dynamicHint,
            style: const TextStyle(color: Color(0xFF3A3631), fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () {
            setState(() {
              final size = MediaQuery.of(context).size;
              if (_xOffset > size.width - 420) _xOffset = size.width - 420;
              if (_yOffset > size.height - 640) _yOffset = size.height - 640;
              _isExpanded = true;
            });
          },
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF7B9A8B), Color(0xFF607C6E)]),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedChat(ContextManager brain) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.05)))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: Color(0xFF607C6E), size: 24),
                  SizedBox(width: 8),
                  Text("Bridge AI", style: TextStyle(color: Color(0xFF3A3631), fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Color(0xFF8A795D)), 
                onPressed: () {
                  setState(() {
                    _isExpanded = false;
                    final size = MediaQuery.of(context).size;
                    _xOffset = size.width - 100; 
                    _yOffset = size.height - 150;
                  });
                }
              )
            ],
          ),
        ),
        
        // Chat Area
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            // 🛠️ BUG FIX: We add +1 to the item count to make room for the Dynamic Header Bubble
            itemCount: _messages.length + (_isTyping ? 1 : 0) + 1, 
            itemBuilder: (context, index) {
              
              // 🛠️ BUG FIX: The very first bubble is ALWAYS the live context greeting. It never saves to history.
              if (index == 0) {
                return _buildChatBubble("Hello! I see you are in ${brain.currentLocation}. How can I help you today?", false);
              }

              // Shift the rest of the messages down by 1 index
              final msgIndex = index - 1;
              if (msgIndex == _messages.length && _isTyping) return _buildTypingIndicator();
              final msg = _messages[msgIndex];
              return _buildChatBubble(msg['text'], msg['isUser']);
            },
          ),
        ),

        // Input Field
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _messageController,
            decoration: InputDecoration(
              hintText: "Ask Bridge AI...",
              filled: true,
              fillColor: const Color(0xFFF2F0E9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send_rounded, color: Color(0xFF607C6E)),
                onPressed: _sendMessage,
              ),
            ),
            onSubmitted: (_) => _sendMessage(),
          ),
        )
      ],
    );
  }

  Widget _buildChatBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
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
            
            // THE VOICE BUTTON
            if (!isUser) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _speak(text), 
                child: Icon(
                  _isSpeaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded, 
                  size: 20, 
                  color: const Color(0xFF8A795D)
                ),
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