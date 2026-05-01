import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- WE SWAPPED THIS TO YOUR NEW ONBOARDING SCREEN ---
import 'ui/screens/onboarding_screen.dart';

void main() async {
  // 1. Ensure Flutter bindings are initialized before calling async methods
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Load the environment variables from your .env file
  try {
    await dotenv.load(fileName: "assets/.env");
  } catch (e) {
    debugPrint("Error loading .env file: $e");
  }

  // 3. Initialize the Supabase Engine using the keys from the .env file
  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl != null && supabaseAnonKey != null) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
    debugPrint("✅ Supabase Initialized Successfully!");
  } else {
    debugPrint("❌ CRITICAL ERROR: Supabase keys not found in .env");
  }

  // 4. Run the App
  runApp(const BridgeAIApp());
}

class BridgeAIApp extends StatelessWidget {
  const BridgeAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bridge AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      // 5. BOOM! The app now starts at the Onboarding Desk!
      home: const OnboardingScreen(), 
    );
  }
}