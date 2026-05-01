import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import 'student_dashboard.dart';
import 'teacher_dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  
  // Default fallback screen while we figure out where they belong
  Widget _destinationScreen = const Scaffold(
    backgroundColor: Color(0xFF0F172A),
    body: Center(child: CircularProgressIndicator(color: Colors.white)),
  );

  @override
  void initState() {
    super.initState();
    _routeUser();
  }

  Future<void> _routeUser() async {
    // 1. Fetch the profile we just created in the Onboarding Screen
    final profile = await _authService.getCurrentUserProfile();

    if (profile != null) {
      final String role = profile['role'] ?? 'student';
      
      // 2. Direct traffic based on their role
      if (role == 'student') {
        _destinationScreen = const StudentDashboard();
      } else {
        _destinationScreen = const TeacherDashboard();
      }
    } else {
      // If something went wrong fetching the profile
      _destinationScreen = const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(
          child: Text(
            "Error loading profile data.", 
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    // 3. Rebuild the UI to show the correct dashboard
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show a sleek loading spinner while we check the database, then load the actual dashboard!
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    
    return _destinationScreen;
  }
}