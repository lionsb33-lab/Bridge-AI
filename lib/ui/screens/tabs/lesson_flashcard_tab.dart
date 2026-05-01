import 'dart:convert'; // Required to decode the AI's JSON response
import 'package:flutter/material.dart';
import '../../../../core/services/ai_service.dart';

class LessonFlashcardTab extends StatelessWidget {
  final List<String>? vocabulary;
  final String gradeLevel;
  final String cambridgeEnquiryGoal;

  const LessonFlashcardTab({
    super.key, 
    this.vocabulary,
    required this.gradeLevel,
    required this.cambridgeEnquiryGoal,
  });

  // Future Supabase Data Structure (Mocked for now)
  List<Map<String, String>> _getMockSupabaseData() {
    return vocabulary?.map((word) {
      return {
        "word": word,
        // The seed guarantees the same word always gets the same mock image
        "imageUrl": "https://picsum.photos/seed/$word/400/400" 
      };
    }).toList() ?? [];
  }

  void _showAiExplanation(BuildContext context, String word) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      isScrollControlled: true, // This allows the sheet to size dynamically
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AiExplanationSheet(
        word: word,
        gradeLevel: gradeLevel,
        cambridgeEnquiryGoal: cambridgeEnquiryGoal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _getMockSupabaseData();

    if (items.isEmpty) {
      return const Center(
        child: Text("No vocabulary found for this lesson.", style: TextStyle(color: Colors.white54)),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85, 
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: () => _showAiExplanation(context, item['word']!),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(
                      item['imageUrl']!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                      },
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E293B),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                  ),
                  child: Text(
                    item['word']!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 16
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The sleek bottom sheet that calls Gemini when a card is clicked
class AiExplanationSheet extends StatefulWidget {
  final String word;
  final String gradeLevel;
  final String cambridgeEnquiryGoal;

  const AiExplanationSheet({
    super.key, 
    required this.word,
    required this.gradeLevel,
    required this.cambridgeEnquiryGoal,
  });

  @override
  State<AiExplanationSheet> createState() => _AiExplanationSheetState();
}

class _AiExplanationSheetState extends State<AiExplanationSheet> {
  final AiService _aiService = AiService();
  String _explanation = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchExplanation();
  }

  Future<void> _fetchExplanation() async {
    try {
      // 1. We bypass the heavy Instructor and use our surgical JSON engine
      final systemPrompt = '''
      You are a friendly vocabulary tutor for a ${widget.gradeLevel} student.
      Your job is to define the word provided by the user.
      Keep it to exactly 2 short, engaging sentences.
      Respond ONLY in valid JSON using this exact schema:
      {
        "definition": "Your 2 sentence explanation here"
      }
      ''';

      final userPrompt = "Define the word: '${widget.word}'. Tie it slightly to this goal: ${widget.cambridgeEnquiryGoal}.";

      // 2. Fetch and parse the strict JSON response
      final rawJson = await _aiService.generateJsonResponse(systemPrompt, userPrompt);
      final data = jsonDecode(rawJson);

      if (mounted) {
        setState(() {
          _explanation = data['definition'] ?? "I couldn't find the definition for this word!";
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Flashcard AI Error: $e");
      if (mounted) {
        setState(() {
          _explanation = "Whoops! The dictionary is currently offline. 📖\n\n(Error: $e)";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      // --- THE LAYOUT FIX 1: Max Height ---
      // Ensures the bottom sheet never takes over the entire screen height
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "About ${widget.word}",
                style: const TextStyle(color: Colors.blueAccent, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white54),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(color: Colors.blueAccent),
              )
            )
          else
            // --- THE LAYOUT FIX 2: Scrolling ---
            // Flexible + SingleChildScrollView prevents the Hazard Tape!
            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  _explanation,
                  style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}