import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import '../ai_prompts/architect_agent.dart';

class AiService {
  // ⚠️ IMPORTANT: Get a free key from aistudio.google.com
  static const String _apiKey = 'AIzaSyCYqTwkfXBVDSNc-_oAZJX_iRs_vmvtykY'; 

  // For the Curriculum Architect (Heavy logic, we use the Pro model)
  Future<String> upgradeSyllabus(String localTopic) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-flash-latest',
        apiKey: _apiKey,
        systemInstruction: Content.system(ArchitectAgent.systemPrompt),
      );
      
      final response = await model.generateContent([
        Content.text("Upgrade this local topic: $localTopic")
      ]);
      
      return response.text ?? "Error generating content.";
    } catch (e) {
      debugPrint("AI Error: $e");
      return "System offline. Please check API Key.";
    }
  }

  // For the Student Chat (Fast, back-and-forth, we use the Flash model)
  ChatSession startTutorSession(String topic) {
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: _apiKey,
      
      // The new "Toddler Level" System Instruction
      systemInstruction: Content.system('''
        You are a friendly, patient, and extremely enthusiastic tutor for a 5-year-old child.
        You are currently teaching a module about: $topic.
        
        YOUR RULES:
        1. Use extremely simple words and short sentences.
        2. Explain complex concepts using fun analogies involving toys, animals, playgrounds, or everyday Rwandan references (like silverback gorillas, Intore dancers, or Agaseke baskets) when helpful.
        3. Use emojis frequently to keep the energy high! 🎈✨
        4. NEVER just give the answer. Instead, give a tiny hint and ask them to guess.
        5. Praise them excitedly when they try.
      '''),
    );
    
    return model.startChat();
  }
}