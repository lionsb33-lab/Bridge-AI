class SyllabusMap {
  final String country;
  final String gradeLevel; // e.g., "Nursery 1"
  final String year;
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
  final String localObjective;
  final List<String> globalExpansionPoints;
  final List<SubUnit> subUnits; // Added this to match the REB structure

  LocalTopic({
    required this.title,
    required this.localObjective,
    required this.globalExpansionPoints,
    required this.subUnits,
  });
}

class SubUnit {
  final String title;
  final String rebLearningGoal;
  final String cambridgeEnquiryGoal; // This is our "Upgrade" target

  SubUnit({
    required this.title,
    required this.rebLearningGoal,
    required this.cambridgeEnquiryGoal,
  });
}