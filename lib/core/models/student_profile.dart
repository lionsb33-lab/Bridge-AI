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

  // --- DATABASE TRANSLATOR (JSON to DART) ---
  factory TopicMastery.fromJson(Map<String, dynamic> json) {
    return TopicMastery(
      topicName: json['topicName'] ?? '',
      subject: json['subject'] ?? '',
      worldStandardScore: (json['worldStandardScore'] ?? 0.0).toDouble(),
      needsFollowUp: json['needsFollowUp'] ?? false,
    );
  }

  // --- DATABASE TRANSLATOR (DART to JSON) ---
  Map<String, dynamic> toJson() => {
    'topicName': topicName,
    'subject': subject,
    'worldStandardScore': worldStandardScore,
    'needsFollowUp': needsFollowUp,
  };
}

class StudentProfile {
  final String studentId;
  final String location; 
  final String localCurriculum; 
  int globalPhysicsElo;
  int globalMathElo;
  bool isProTier; 
  List<TopicMastery> topicHistory;

  StudentProfile({
    required this.studentId,
    this.location = "Kigali, Rwanda",
    this.localCurriculum = "Rwanda CBC (S4)", 
    this.globalPhysicsElo = 1000, 
    this.globalMathElo = 1000,
    this.isProTier = false, 
    this.topicHistory = const [],
  });

  // --- DATABASE TRANSLATOR (JSON to DART) ---
  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      studentId: json['studentId'] ?? '',
      location: json['location'] ?? 'Kigali, Rwanda',
      localCurriculum: json['localCurriculum'] ?? 'Rwanda CBC',
      globalPhysicsElo: json['globalPhysicsElo'] ?? 1000,
      globalMathElo: json['globalMathElo'] ?? 1000,
      isProTier: json['isProTier'] ?? false,
      topicHistory: (json['topicHistory'] as List<dynamic>?)
              ?.map((e) => TopicMastery.fromJson(e))
              .toList() ?? [],
    );
  }

  // --- DATABASE TRANSLATOR (DART to JSON) ---
  Map<String, dynamic> toJson() => {
    'studentId': studentId,
    'location': location,
    'localCurriculum': localCurriculum,
    'globalPhysicsElo': globalPhysicsElo,
    'globalMathElo': globalMathElo,
    'isProTier': isProTier,
    'topicHistory': topicHistory.map((e) => e.toJson()).toList(),
  };
}