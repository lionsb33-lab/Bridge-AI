import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../ai_prompts/instructor_agent.dart'; 
import '../ai_prompts/architect_agent.dart'; 

class AiService {
  String get _apiKey {
    final key = dotenv.env['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      debugPrint("❌ CRITICAL ERROR: GEMINI_API_KEY not found in .env file.");
      return ''; 
    }
    return key;
  }

  /// 1. THE JSON ENGINE (Used by the Orchestrator)
  Future<String> generateJsonResponse(String systemPrompt, String userPrompt) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        systemInstruction: Content.system(systemPrompt),
        generationConfig: GenerationConfig(responseMimeType: 'application/json'), 
      );
      
      final response = await model.generateContent([Content.text(userPrompt)]);
      return response.text ?? '{}'; 
    } catch (e) {
      debugPrint("❌ AI Pipeline Error: $e");
      throw Exception("The AI Engine is currently offline.");
    }
  }

  /// 2. THE LIVE CHAT ENGINE
  ChatSession startTutorSession({
    required String topic, 
    required String gradeLevel, 
    required String cambridgeGoal,
    List<String>? vocabulary, 
  }) {
    String basePrompt = InstructorAgent.systemPrompt;
    String lessonContext = '\n\nCURRENT LESSON CONTEXT:\nStudent Level: $gradeLevel\nTopic: $topic\nCambridge Goal: $cambridgeGoal\n';

    if (vocabulary != null && vocabulary.isNotEmpty) {
      lessonContext += '\nCritically important: Seamlessly integrate the following Kinyarwanda vocabulary words: ${vocabulary.join(", ")}.';
    }

    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(basePrompt + lessonContext),
    );
    
    return model.startChat();
  }

  /// 3. LEGACY COMPATIBILITY (Fixes the UI Crash!)
  /// We leave this here so teacher_dashboard and lesson_flashcard_tab don't break.
  Future<String> upgradeSyllabus(String detailedPrompt) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        systemInstruction: Content.system(ArchitectAgent.systemPrompt),
      );
      
      final response = await model.generateContent([
        Content.text("Upgrade this lesson context: $detailedPrompt")
      ]);
      
      return response.text ?? "Error: No text generated.";
    } catch (e) {
      debugPrint("Architect Error: $e");
      return "The Architect is currently offline.";
    }
  }
}