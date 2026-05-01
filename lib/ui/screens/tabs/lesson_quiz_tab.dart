import 'package:flutter/material.dart';

class QuizItem {
  final String id;
  final String name;
  final String category; 
  final String imageUrl;

  QuizItem({required this.id, required this.name, required this.category, required this.imageUrl});
}

class LessonQuizTab extends StatefulWidget {
  // Added context parameters so the quiz knows what lesson it belongs to!
  final String topic;
  final String gradeLevel;

  const LessonQuizTab({
    super.key,
    required this.topic,
    required this.gradeLevel,
  });

  @override
  State<LessonQuizTab> createState() => _LessonQuizTabState();
}

class _LessonQuizTabState extends State<LessonQuizTab> {
  // Future: The AI Orchestrator will generate these categories dynamically based on the topic
  final List<String> _categories = ["Imbuto", "Imboga"]; 
  
  late List<QuizItem> _availableItems;
  final Map<String, List<QuizItem>> _droppedItems = {};
  int _score = 0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    for (var cat in _categories) {
      _droppedItems[cat] = [];
    }
    
    // Mock data representing the REB vocabulary for this specific lesson
    _availableItems = [
      QuizItem(id: "1", name: "Imineke", category: "Imbuto", imageUrl: "https://picsum.photos/seed/banana/100"),
      QuizItem(id: "2", name: "Ishu", category: "Imboga", imageUrl: "https://picsum.photos/seed/cabbage/100"),
      QuizItem(id: "3", name: "Amapapayi", category: "Imbuto", imageUrl: "https://picsum.photos/seed/papaya/100"),
      QuizItem(id: "4", name: "Karoti", category: "Imboga", imageUrl: "https://picsum.photos/seed/carrot/100"),
    ];
    _availableItems.shuffle(); 
  }

  void _onItemDropped(QuizItem item, String targetCategory) {
    setState(() {
      _availableItems.removeWhere((element) => element.id == item.id);
      _droppedItems[targetCategory]!.add(item);

      if (item.category == targetCategory) {
        _score += 10;
      } else {
        // Prevent the score from dropping below zero to keep students motivated!
        _score = (_score - 5).clamp(0, 100); 
      }
    });
  }

  // --- THE EXAMINER HOOK ---
  // This simulates sending the final score to our AiOrchestrator to update the Elo
  Future<void> _submitScoreToExaminer() async {
    setState(() => _isSubmitting = true);
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    debugPrint("🏆 Score of $_score submitted to Global Examiner for ${widget.topic}!");
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Score verified by Global Examiner! Elo updated. 📈"),
          backgroundColor: Colors.green,
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildScoreHeader(),
        
        Expanded(
          flex: 3,
          child: Row(
            children: _categories.map((cat) => Expanded(child: _buildDropZone(cat))).toList(),
          ),
        ),
        
        const Divider(color: Colors.white10, height: 1),
        
        Expanded(
          flex: 2,
          child: _buildDraggableBank(),
        ),
      ],
    );
  }

  Widget _buildScoreHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Quiz: ${widget.topic}", style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
            ),
            child: Text("Score: $_score", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDropZone(String categoryName) {
    return DragTarget<QuizItem>(
      onAcceptWithDetails: (details) => _onItemDropped(details.data, categoryName),
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        final items = _droppedItems[categoryName]!;

        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isHovered ? const Color(0xFF334155) : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isHovered ? Colors.blueAccent : Colors.white.withValues(alpha: 0.05),
              width: isHovered ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  categoryName.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isCorrect = item.category == categoryName;
                    
                    return Card(
                      color: const Color(0xFF0F172A),
                      child: ListTile(
                        leading: CircleAvatar(backgroundImage: NetworkImage(item.imageUrl), radius: 16),
                        title: Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 13)),
                        trailing: Icon(
                          isCorrect ? Icons.check_circle : Icons.cancel,
                          color: isCorrect ? Colors.green : Colors.redAccent,
                          size: 18,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDraggableBank() {
    if (_availableItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 48),
            const SizedBox(height: 16),
            Text("Final Score: $_score", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _isSubmitting 
              ? const CircularProgressIndicator(color: Colors.blueAccent)
              : ElevatedButton.icon(
                  onPressed: _submitScoreToExaminer,
                  icon: const Icon(Icons.analytics, color: Colors.white),
                  label: const Text("Submit to Global Examiner", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                )
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, 
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _availableItems.length,
      itemBuilder: (context, index) {
        final item = _availableItems[index];
        return Draggable<QuizItem>(
          data: item,
          feedback: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: 0.8,
              child: _buildDraggableCard(item, isDragging: true),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.3,
            child: _buildDraggableCard(item),
          ),
          child: _buildDraggableCard(item),
        );
      },
    );
  }

  Widget _buildDraggableCard(QuizItem item, {bool isDragging = false}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF334155),
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDragging 
            ? [BoxShadow(color: Colors.blueAccent.withValues(alpha: 0.5), blurRadius: 12)]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(item.imageUrl, fit: BoxFit.cover),
      ),
    );
  }
}