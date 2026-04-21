import 'package:flutter/foundation.dart';
import '../ai_prompts/architect_agent.dart';

class AiOrchestrator {
  Future<String> generateWorldClassPlan(String localTopic, String localObjective) async {
    String activePrompt = ArchitectAgent.systemPrompt;
    
    // Using debugPrint fixes the 'avoid_print' warning
    debugPrint("Architect Instructions: $activePrompt"); 
    
    return "ARCHITECT_MODE: Upgrading topic '$localTopic' to World Standards.";
  }
}