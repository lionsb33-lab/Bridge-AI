import 'package:flutter/material.dart';
import 'lesson_chat_screen.dart';
import '../../core/models/student_profile.dart';
import '../../core/services/ai_service.dart';
import '../../core/models/syllabus_map.dart';
import '../../core/data/rubrics/rwandan_nursery_syllabus.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final AiService _aiService = AiService();
  int _selectedGradeIndex = 0; // Toggle between N1, N2, N3
  bool _isUpgrading = false;
  String? _loadingMessage;

  // The "Architect" logic that bridges REB and Cambridge
  Future<void> _launchUpgradedSubUnit(SubUnit subUnit, LocalTopic parentTopic) async {
    setState(() {
      _isUpgrading = true;
      _loadingMessage = "Architecting ${subUnit.title}...\nInjecting Cambridge Enquiry Standards ✨";
    });

    final prompt = """
      Level: ${fullRwandanCambridgeSyllabus[_selectedGradeIndex].gradeLevel}
      Module: ${parentTopic.title}
      Specific Lesson: ${subUnit.title}
      REB Local Goal: ${subUnit.rebLearningGoal}
      Cambridge Global Upgrade: ${subUnit.cambridgeEnquiryGoal}
    """;

    await _aiService.upgradeSyllabus(prompt);

    setState(() => _isUpgrading = false);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonChatScreen(
          topic: "${subUnit.title} (${parentTopic.title})",
          student: StudentProfile(studentId: "user_001"),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final syllabus = fullRwandanCambridgeSyllabus[_selectedGradeIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Text('Syllabus Architect', style: TextStyle(color: Colors.white, fontSize: 18)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: _buildGradeTabs(),
        ),
      ),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: syllabus.requiredTopics.length,
            itemBuilder: (context, index) {
              final topic = syllabus.requiredTopics[index];
              return _buildExpandableTopicCard(topic);
            },
          ),
          if (_isUpgrading) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  // Segmented control to switch between Nursery 1, 2, and 3
  Widget _buildGradeTabs() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(fullRwandanCambridgeSyllabus.length, (index) {
          bool isSelected = _selectedGradeIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedGradeIndex = index),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blueAccent : const Color(0xFF334155),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                fullRwandanCambridgeSyllabus[index].gradeLevel,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white60,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildExpandableTopicCard(LocalTopic topic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFF334155),
            child: Icon(Icons.account_tree_outlined, color: Colors.blueAccent, size: 20),
          ),
          title: Text(
            topic.title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            topic.localObjective,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          children: [
            const Divider(color: Colors.white10, height: 1),
            ...topic.subUnits.map((sub) => _buildSubUnitTile(sub, topic)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSubUnitTile(SubUnit sub, LocalTopic parent) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      title: Text(sub.title, style: const TextStyle(color: Colors.white, fontSize: 14)),
      subtitle: Text(sub.rebLearningGoal, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      trailing: Wrap(
        spacing: 8,
        children: [
          _buildBadge("REB", Colors.green),
          _buildBadge("Cambridge+", Colors.orange),
          const Icon(Icons.chevron_right, color: Colors.white24),
        ],
      ),
      onTap: () => _launchUpgradedSubUnit(sub, parent),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: const Color(0xFF0F172A).withOpacity(0.95),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.blueAccent, strokeWidth: 3),
            const SizedBox(height: 24),
            Text(
              _loadingMessage ?? "Upgrading...",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5, letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}