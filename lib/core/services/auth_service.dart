/*
======================================================================
📄 FILE: lib/core/services/auth_service.dart
🎯 PURPOSE: The "Engine Room" that manages all secure communication between Flutter and Supabase.
🧩 KEY COMPONENTS: 
   - User Sign-up & Profile Creation
   - User Sign-In (NEW! The Front Door)
   - Fetching Current User Profile 
   - Fetching Display Name
   - Secure Sign Out
======================================================================
*/

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // 1. Sign up a NEW user
  Future<void> signUpWithProfile({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
    required String whatsappNumber,
    required String selectedCountry,
    required String selectedGrade,
  }) async {
    final AuthResponse res = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    final String? userId = res.user?.id;

    if (userId != null) {
      await _supabase.from('profiles').insert({
        'id': userId,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
        'whatsapp_number': whatsappNumber,
        'country': selectedCountry,
        'grade': selectedGrade,
      });
    }
  }

  // 2. Sign in an EXISTING user (🛠️ THE FIX!)
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // 3. Get the current user's profile row
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();
    
    return data;
  }

  // Gets a temporary name while the app loads the real profile
  String getUserDisplayName() {
    final user = _supabase.auth.currentUser;
    if (user == null) return "Scholar";
    return user.email?.split('@')[0] ?? "Scholar";
  }

  // Sign Out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}