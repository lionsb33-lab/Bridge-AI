import 'package:flutter/material.dart';
import '../../../core/models/student_profile.dart';
import 'tabs/lesson_flashcard_tab.dart'; // We will build this next
import 'tabs/lesson_chat_tab.dart';
import 'tabs/lesson_quiz_tab.dart';      // We will build this later

class LessonHubScreen extends StatelessWidget {
  final StudentProfile student;
  final String topic;
  final String gradeLevel;
  final String cambridgeEnquiryGoal;
  final List<String>? vocabulary;

  const LessonHubScreen({
    super.key,
    required this.student,
    required this.topic,
    required this.gradeLevel,
    required this.cambridgeEnquiryGoal,
    this.vocabulary,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // 3 Phases: Learn, Ask, Challenge
      initialIndex: 0,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(topic, style: const TextStyle(color: Colors.white, fontSize: 16)),
              Text(gradeLevel, style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          bottom: const TabBar(
            indicatorColor: Colors.blueAccent,
            indicatorWeight: 3,
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(icon: Icon(Icons.grid_view_rounded), text: "1. Learn"),
              Tab(icon: Icon(Icons.chat_bubble_outline_rounded), text: "2. Ask"),
              Tab(icon: Icon(Icons.extension_rounded), text: "3. Quiz"),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(), // Prevents accidental swiping while dragging items or chatting
          children: [
            // Phase 1: Visual Flashcards
            // Phase 1: Visual Flashcards
            LessonFlashcardTab(
              vocabulary: vocabulary,
              gradeLevel: gradeLevel,
              cambridgeEnquiryGoal: cambridgeEnquiryGoal,
            ),
            
            // Phase 2: AI Tutor Chat (Your refactored code)
            LessonChatTab(
              student: student,
              topic: topic,
              gradeLevel: gradeLevel,
              cambridgeEnquiryGoal: cambridgeEnquiryGoal,
              vocabulary: vocabulary,
            ),
            
            // Phase 3: Interactive Challenge
            LessonQuizTab(
  topic: topic, // Removed 'widget.'
  gradeLevel: gradeLevel, // Removed 'widget.'
),
          ],
        ),
      ),
    );
  }
}