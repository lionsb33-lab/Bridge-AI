/*
======================================================================
📄 FILE: lib/ui/screens/student_dashboard.dart
🎯 PURPOSE: The main "Desk" for students.
🧩 KEY COMPONENTS: 
   - 🛠️ NEW: Injects ContextManager at the top level.
   - Updates the Brain when navigation changes.
======================================================================
*/
import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:provider/provider.dart'; // 🛠️ IMPORT PROVIDER
import '../../core/providers/context_manager.dart'; // 🛠️ IMPORT THE BRAIN
import '../../core/services/auth_service.dart';
import '../widgets/sidebar.dart';       
import '../widgets/subject_card.dart';  
import '../widgets/smart_companion.dart'; 
import 'onboarding_screen.dart'; 
import 'library_screen.dart'; 

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final AuthService _authService = AuthService();
  
  int _activeMainScreen = 0; 
  late String _studentName;
  String _gradeLevel = "..."; 

  final GlobalKey _sidebarKey = GlobalKey();
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _subjectsKey = GlobalKey();
  final GlobalKey _aiCompanionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _studentName = _authService.getUserDisplayName();
    _loadProfileData();

    ShowcaseView.register();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowcaseView.get().startShowCase([
        _sidebarKey,
        _heroKey,
        _subjectsKey,
        _aiCompanionKey,
      ]);
    });
  }

  @override
  void dispose() {
    try {
      ShowcaseView.get().unregister();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final profile = await _authService.getCurrentUserProfile();
    if (profile != null && mounted) {
      setState(() {
        _gradeLevel = profile['grade'] ?? "Primary 1";
        if (profile['first_name'] != null && profile['first_name'].toString().trim().isNotEmpty) {
          _studentName = profile['first_name'];
        }
      });
    }
  }

  Future<void> _handleLogout() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🛠️ THE INJECTION: Wrap the whole dashboard in the Brain
    return ChangeNotifierProvider(
      create: (context) => ContextManager(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F0E9),
        body: Stack(
          children: [
            Row(
              children: [
                Showcase(
                  key: _sidebarKey,
                  description: 'Use this menu to switch between your Desk and the Global Library.',
                  // 🛠️ Wrap Sidebar in Builder to access the Provider context
                  child: Builder(
                    builder: (context) {
                      return Sidebar(
                        selectedIndex: _activeMainScreen,
                        onItemSelected: (index) {
                          setState(() => _activeMainScreen = index);
                          
                          // 🛠️ UPDATE THE BRAIN! Tell the AI where the user went.
                          Provider.of<ContextManager>(context, listen: false).updateLocation(
                            index == 0 ? "My Desk" : "Global Library"
                          );
                        },
                        onLogout: _handleLogout,
                      );
                    }
                  ),
                ),

                Expanded(
                  child: Container(
                    color: const Color(0xFFF2F0E9),
                    padding: const EdgeInsets.all(40.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _activeMainScreen == 0 ? _buildMyDesk() : const LibraryScreen(),
                    ),
                  ),
                ),
              ],
            ),

            SmartCompanion(showcaseKey: _aiCompanionKey), 
          ],
        ),
      ),
    );
  }

  Widget _buildMyDesk() {
    return CustomScrollView(
      key: const ValueKey('my_desk'),
      slivers: [
        SliverList(
          delegate: SliverChildListDelegate([
            
            // --- HEADER ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Welcome back, $_studentName 👋", style: const TextStyle(color: Color(0xFF3A3631), fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text("Here is your learning plan for today.", style: TextStyle(color: Color(0xFF7C766C), fontSize: 16)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFFE6DFD1), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFDFD7C7))),
                  child: Text(_gradeLevel, style: const TextStyle(color: Color(0xFF8A795D), fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const SizedBox(height: 40),

            Showcase(
              key: _heroKey,
              description: 'This is your active learning module. You can start your session from here!',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF7B9A8B), Color(0xFF99B5A6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: const Color(0xFF7B9A8B).withValues(alpha: 0.2), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Your AI Tutor is ready.", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        SizedBox(height: 12),
                        Text("Let's tackle that Cambridge Math module together.", style: TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF2F0E9), 
                        foregroundColor: const Color(0xFF607C6E), 
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text("Start Session", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            const Text("Core Subjects", style: TextStyle(color: Color(0xFF3A3631), fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            
            Showcase(
              key: _subjectsKey,
              description: 'Click any of these subjects to dive into your textbooks and past papers.',
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                shrinkWrap: true,
                childAspectRatio: 1.5,
                physics: const NeverScrollableScrollPhysics(),
                children: const [ 
                  SubjectCard(title: "Mathematics", subtitle: "40% Cambridge Integration", icon: Icons.calculate_rounded, accentColor: Color(0xFF86A3B8)),
                  SubjectCard(title: "Science", subtitle: "Local Flora & Global Biology", icon: Icons.science_rounded, accentColor: Color(0xFF8EAC9A)),
                  SubjectCard(title: "English", subtitle: "Reading & Comprehension", icon: Icons.menu_book_rounded, accentColor: Color(0xFFD4A38C)),
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }
}