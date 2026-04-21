class TopicMastery {
  final String topicName;
  final String subject;
  double worldStandardScore; 
  bool needsFollowUp;

  TopicMastery({
    required this.topicName,
    required this.subject,
    this.worldStandardScore = 0.0,
    this.needsFollowUp = false,
  });
}

class StudentProfile {
  final String studentId;
  final String location; 
  final String localCurriculum; 
  int globalPhysicsElo;
  int globalMathElo;
  bool isProTier; 

  // ADD THIS LINE:
  List<TopicMastery> topicHistory;

  StudentProfile({
    required this.studentId,
    this.location = "Kigali, Rwanda",
    this.localCurriculum = "Rwanda CBC (S4)", 
    this.globalPhysicsElo = 1000, 
    this.globalMathElo = 1000,
    this.isProTier = false, 
    this.topicHistory = const [], // Initialize empty
  });
}