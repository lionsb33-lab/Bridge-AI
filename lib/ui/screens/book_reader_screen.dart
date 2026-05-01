/*
======================================================================
📄 FILE: lib/ui/screens/book_reader_screen.dart
🎯 PURPOSE: The Global Library's synchronized Audiobook Player.
🧩 KEY COMPONENTS: 
   - Accepts chunks of text (contentChunks) for optimized reading.
   - Integrated flutter_tts with auto-advance logic.
   - Floating audio control bar (Play, Pause, Skip, Rewind).
   - Dynamic highlighting of the paragraph currently being read.
======================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class BookReaderScreen extends StatefulWidget {
  final String bookTitle;
  final List<String> contentChunks;

  const BookReaderScreen({
    super.key,
    required this.bookTitle,
    required this.contentChunks,
  });

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  
  // --- AUDIOBOOK STATE ---
  int _currentChunkIndex = 0; // Tracks which paragraph we are on
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  // 🛠️ SETUP THE VOICE ENGINE FOR AUDIOBOOKS
  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.45); // Slightly slower for reading comprehension
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() {
      if (mounted) setState(() => _isPlaying = true);
    });

    // 🛠️ THE MAGIC LOOP: Automatically read the next chunk when one finishes
    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        if (_currentChunkIndex < widget.contentChunks.length - 1) {
          setState(() => _currentChunkIndex++); // Move to next paragraph
          _speakCurrentChunk(); // Read it!
        } else {
          setState(() => _isPlaying = false); // Book finished!
        }
      }
    });

    _flutterTts.setErrorHandler((msg) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  // --- AUDIO CONTROLS ---
  Future<void> _speakCurrentChunk() async {
    if (widget.contentChunks.isEmpty) return;
    await _flutterTts.speak(widget.contentChunks[_currentChunkIndex]);
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _flutterTts.stop();
      setState(() => _isPlaying = false);
    } else {
      _speakCurrentChunk();
    }
  }

  Future<void> _skipNext() async {
    await _flutterTts.stop();
    if (_currentChunkIndex < widget.contentChunks.length - 1) {
      setState(() => _currentChunkIndex++);
      if (_isPlaying) _speakCurrentChunk();
    }
  }

  Future<void> _skipPrevious() async {
    await _flutterTts.stop();
    if (_currentChunkIndex > 0) {
      setState(() => _currentChunkIndex--);
      if (_isPlaying) _speakCurrentChunk();
    }
  }

  // 🛠️ CRITICAL: Always stop the audio when leaving the screen!
  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F6), // Ultimate reading Zen mode
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF3A3631)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.bookTitle,
          style: const TextStyle(color: Color(0xFF3A3631), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // --- THE BOOK CONTENT ---
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(40, 20, 40, 120), // Extra bottom padding for the control bar
            itemCount: widget.contentChunks.length,
            itemBuilder: (context, index) {
              final isReadingThisChunk = index == _currentChunkIndex;

              return GestureDetector(
                onTap: () async {
                  // 🛠️ UX BONUS: Tap any paragraph to immediately start reading from there!
                  await _flutterTts.stop();
                  setState(() {
                    _currentChunkIndex = index;
                    _isPlaying = true;
                  });
                  _speakCurrentChunk();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isReadingThisChunk ? const Color(0xFFE6DFD1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isReadingThisChunk ? const Color(0xFFDFD7C7) : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    widget.contentChunks[index],
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.6,
                      // Highlight the text color if it's currently being read
                      color: isReadingThisChunk ? const Color(0xFF3A3631) : const Color(0xFF7C766C),
                      fontWeight: isReadingThisChunk ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),

          // --- THE FLOATING AUDIO CONTROLS ---
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF3A3631),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded, color: Colors.white),
                    onPressed: _currentChunkIndex > 0 ? _skipPrevious : null,
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFF607C6E),
                      child: Icon(
                        _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white),
                    onPressed: _currentChunkIndex < widget.contentChunks.length - 1 ? _skipNext : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}