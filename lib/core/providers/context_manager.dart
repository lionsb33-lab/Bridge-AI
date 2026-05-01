/*
======================================================================
📄 FILE: lib/core/providers/context_manager.dart
🎯 PURPOSE: "The Brain" - Tracks user context and powers the AI Companion.
🧩 KEY COMPONENTS: 
   - Tracks current screen and active subject.
   - Generates dynamic, proactive hints based on location.
======================================================================
*/

import 'package:flutter/material.dart';

class ContextManager extends ChangeNotifier {
  // --- The Brain's Memory ---
  String _currentLocation = "My Desk"; 
  String? _activeSubject; 
  String _learningMode = "Class Mode"; 

  // --- Getters (How the UI reads the Brain) ---
  String get currentLocation => _currentLocation;
  String? get activeSubject => _activeSubject;
  String get learningMode => _learningMode;

  // 🛠️ THE MAGIC: Dynamic hints based on what the user is looking at!
  String get proactiveHint {
    if (_currentLocation == "My Desk") {
      return "Ready to start your learning plan?";
    } else if (_currentLocation == "Global Library") {
      return _activeSubject != null
          ? "Need help understanding $_activeSubject?"
          : "Looking for a specific book?";
    }
    return "How can I help you today?";
  }

  // --- Setters (How the App updates the Brain) ---
  void updateLocation(String location, {String? subject}) {
    _currentLocation = location;
    _activeSubject = subject;
    notifyListeners(); // This broadcasts the update to the Companion!
  }

  void setLearningMode(String mode) {
    _learningMode = mode;
    notifyListeners();
  }
}