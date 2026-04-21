class SyllabusMap {
  final String country;
  final String gradeLevel; // e.g., "P1", "S4"
  final String year; 
  
  // The Key: A list of all topics required by the local government
  final List<LocalTopic> requiredTopics;

  SyllabusMap({
    required this.country,
    required this.gradeLevel,
    required this.year,
    required this.requiredTopics,
  });
}

class LocalTopic {
  final String title;
  final String localObjective; // What the local gov says they must know
  final List<String> globalExpansionPoints; // What the AI will "Inject" to reach Harvard standards

  LocalTopic({
    required this.title, 
    required this.localObjective, 
    this.globalExpansionPoints = const [],
  });
}