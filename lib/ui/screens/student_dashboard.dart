import 'package:flutter/material.dart';
import '../../core/models/student_profile.dart'; // Ensure this import is correct
import 'lesson_chat_screen.dart';

class StudentDashboard extends StatelessWidget {
  final StudentProfile student;

  // Fix: Use super.key for modern Flutter (removes the 'use_super_parameters' warning)
  const StudentDashboard({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final priorityUpgrades = student.topicHistory
        .where((t) => t.worldStandardScore < 0.8 && t.needsFollowUp)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Aura Command Center', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildContextPill(Icons.public, 'Target: Cambridge Standard', Colors.blueAccent),
            const SizedBox(height: 30),
            
            // Stats Row
            Row(
              children: [
                Expanded(child: _buildStatCard('Physics', student.globalPhysicsElo.toString(), Colors.cyanAccent)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Math', student.globalMathElo.toString(), Colors.purpleAccent)),
              ],
            ),

            if (priorityUpgrades.isNotEmpty) ...[
              const SizedBox(height: 40),
              ...priorityUpgrades.map((topic) => _buildUpgradeCard(context, topic)),
            ],

            const SizedBox(height: 40),
            _buildActionButton(
              title: 'Launch New Lesson',
              subtitle: 'Current: Newtonian Mechanics',
              icon: Icons.rocket_launch,
              color: Colors.white10,
              textColor: Colors.white,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (context) => LessonChatScreen(student: student, topic: 'Newtonian Mechanics'))),
            ),
          ],
        ),
      ),
    );
  }

  // --- RE-ADDING MISSING HELPERS WITH UPDATED COLOR SYNTAX ---

  Widget _buildContextPill(IconData icon, String text, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05), // Modern syntax
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildUpgradeCard(BuildContext context, TopicMastery topic) {
    return ListTile(
      tileColor: Colors.amber.withValues(alpha: 0.05),
      title: Text(topic.topicName, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.bolt, color: Colors.amber),
    );
  }

  Widget _buildActionButton({required String title, required String subtitle, required IconData icon, required Color color, required Color textColor, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 16),
            Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}