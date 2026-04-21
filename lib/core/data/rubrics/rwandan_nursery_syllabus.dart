import '../../models/syllabus_map.dart';

// Helper function to keep our code clean
List<SubUnit> _buildSubUnits(String reb, String cambridge) {
  return [SubUnit(title: "Main Lesson", rebLearningGoal: reb, cambridgeEnquiryGoal: cambridge)];
}

final List<SyllabusMap> fullRwandanCambridgeSyllabus = [
  // ==========================================
  // NURSERY 1: THE DISCOVERY YEAR
  // ==========================================
  SyllabusMap(
    country: "Rwanda",
    gradeLevel: "Nursery 1",
    year: "2026",
    requiredTopics: [
      LocalTopic(
        title: "Ibidukikije (Nature & Science)",
        localObjective: "Identify plants and animals.",
        globalExpansionPoints: ["Senses"],
        subUnits: _buildSubUnits("Name a cow and a bean.", "Describe textures: Is the cow's fur soft?"),
      ),
      LocalTopic(
        title: "Imibare (Mathematics)",
        localObjective: "Numbers 1-5.",
        globalExpansionPoints: ["Patterns"],
        subUnits: _buildSubUnits("Recognize number 1.", "Find one object in the room."),
      ),
      LocalTopic(
        title: "Ikoranabuhanga (Digital Literacy)",
        localObjective: "Identify tech parts.",
        globalExpansionPoints: ["Cambridge Coding"],
        subUnits: _buildSubUnits("Identify a screen.", "Logical sequence: First we turn it on, then we play."),
      ),
      // ... Add the other 4 chapters here similarly for N1
    ],
  ),

  // ==========================================
  // NURSERY 2: THE CATEGORY YEAR
  // ==========================================
  SyllabusMap(
    country: "Rwanda",
    gradeLevel: "Nursery 2",
    year: "2026",
    requiredTopics: [
      LocalTopic(
        title: "Ibidukikije (Nature & Science)",
        localObjective: "Classify living things.",
        globalExpansionPoints: ["Habitats"],
        subUnits: _buildSubUnits("Know that fish live in water.", "Enquiry: Why do fish have fins but cows have legs?"),
      ),
      LocalTopic(
        title: "Imibare (Mathematics)",
        localObjective: "Numbers 1-10 & Shapes.",
        globalExpansionPoints: ["Geometry"],
        subUnits: _buildSubUnits("Count to 10.", "Spatial awareness: Put the ball 'Inside' the box."),
      ),
      LocalTopic(
        title: "Ikoranabuhanga (Digital Literacy)",
        localObjective: "Intro to Logic.",
        globalExpansionPoints: ["Computational Thinking"],
        subUnits: _buildSubUnits("Use a mouse/touch.", "Algorithmic thinking: Give a friend 'directions' to move."),
      ),
      LocalTopic(
        title: "Ubugeni (Arts & Culture)",
        localObjective: "Rwandan Traditions.",
        globalExpansionPoints: ["Color Theory"],
        subUnits: _buildSubUnits("Dance the Umushayayo.", "Mixing colors: What happens if we mix Blue and Yellow?"),
      ),
      // ... Add the remaining chapters (Health, Family, English)
    ],
  ),

  // ==========================================
  // NURSERY 3: THE SYSTEMS YEAR
  // ==========================================
  SyllabusMap(
    country: "Rwanda",
    gradeLevel: "Nursery 3",
    year: "2026",
    requiredTopics: [
      LocalTopic(
        title: "Ibidukikije (Nature & Science)",
        localObjective: "Environmental protection.",
        globalExpansionPoints: ["Sustainability"],
        subUnits: _buildSubUnits("How to plant a tree.", "Eco-System: Why do bees need flowers?"),
      ),
      LocalTopic(
        title: "Imibare (Mathematics)",
        localObjective: "Basic addition/subtraction concepts.",
        globalExpansionPoints: ["Data Handling"],
        subUnits: _buildSubUnits("Take away 1 from 3.", "Graphing: How many kids like apples vs bananas?"),
      ),
      LocalTopic(
        title: "Ikoranabuhanga (Digital Literacy)",
        localObjective: "Creating with tech.",
        globalExpansionPoints: ["Advanced Logic"],
        subUnits: _buildSubUnits("Identify a safe adult online.", "Debugging: Fixing a sequence that went wrong."),
      ),
      // ... Add the remaining chapters (Health, Family, English, Arts)
    ],
  ),
];