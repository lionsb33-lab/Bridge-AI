/*
======================================================================
📄 FILE: lib/ui/screens/onboarding_screen.dart
🎯 PURPOSE: The Landing Page and Multi-Step Registration Wizard + Login.
🧩 KEY COMPONENTS: 
   - Uses the extracted OnboardingCarousel Lego Brick.
   - Fixed Flutter 3.22 Dropdown 'value' deprecation warning.
   - Updated to Zen/Nordic aesthetic.
======================================================================
*/

import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../widgets/onboarding_carousel.dart'; // 🛠️ IMPORTING THE NEW CAROUSEL BRICK
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final AuthService _authService = AuthService();

  bool _isLoginMode = false; 
  int _currentStep = 1;
  bool _isLoading = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  String _selectedRole = 'student';
  String _selectedCountry = 'Rwanda';
  String _selectedGrade = 'Primary 1';

  final Map<String, String> _countryPrefixes = {
    'Rwanda': '🇷🇼 +250 ',
    'UK': '🇬🇧 +44 ',
  };

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 1 && (_emailController.text.isEmpty || _passwordController.text.length < 6)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid email and a 6+ character password.')));
      return;
    }
    if (_currentStep == 2 && (_firstNameController.text.isEmpty || _lastNameController.text.isEmpty || _whatsappController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill out all personal details.')));
      return;
    }
    
    setState(() {
      if (_currentStep < 3) _currentStep++;
    });
  }

  void _prevStep() {
    setState(() {
      if (_currentStep > 1) _currentStep--;
    });
  }

  Future<void> _handleAuth() async {
    setState(() => _isLoading = true);
    try {
      if (_isLoginMode) {
        await _authService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        await _authService.signUpWithProfile(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          role: _selectedRole,
          whatsappNumber: _whatsappController.text.trim(),
          selectedCountry: _selectedCountry,
          selectedGrade: _selectedGrade,
        );
      }
      if (mounted) {
        Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F0E9), // 🛠️ Zen Oat Background
      body: Row(
        children: [
          // 🛠️ PLUGGING IN THE CAROUSEL BRICK
          if (isDesktop)
            const Expanded(
              flex: 5,
              child: OnboardingCarousel(),
            ),

          Expanded(
            flex: 6,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _isLoginMode ? _buildLoginForm() : _buildSignupWizard(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return KeyedSubtree(
      key: const ValueKey('login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Welcome Back 👋", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF3A3631))),
          const SizedBox(height: 8),
          const Text("Log in to access your learning desk.", style: TextStyle(fontSize: 16, color: Color(0xFF7C766C))),
          const SizedBox(height: 30),
          _buildInputField(label: "Email Address", controller: _emailController, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 20),
          _buildInputField(label: "Password", controller: _passwordController, isPassword: true),
          const SizedBox(height: 40),
          _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF607C6E))) 
              : _buildPrimaryButton("Log In", _handleAuth),
          const SizedBox(height: 24),
          Center(
            child: TextButton(
              onPressed: () => setState(() => _isLoginMode = false),
              child: const Text("Don't have an account? Sign Up", style: TextStyle(color: Color(0xFF607C6E), fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSignupWizard() {
    return KeyedSubtree(
      key: const ValueKey('signup'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Welcome to Bridge AI 👋", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF3A3631))),
              Text("Step $_currentStep of 3", style: const TextStyle(color: Color(0xFF86A3B8), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          const Text("Let's set up your personalized learning desk.", style: TextStyle(fontSize: 16, color: Color(0xFF7C766C))),
          const SizedBox(height: 30),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(animation),
                  child: child,
                ),
              );
            },
            child: _buildCurrentFormStep(),
          ),

          if (_currentStep == 1) ...[
            const SizedBox(height: 24),
            Center(
              child: TextButton(
                onPressed: () => setState(() => _isLoginMode = true),
                child: const Text("Already have an account? Log In", style: TextStyle(color: Color(0xFF607C6E), fontWeight: FontWeight.bold)),
              ),
            )
          ]
        ],
      ),
    );
  }

  Widget _buildCurrentFormStep() {
    if (_currentStep == 1) return _buildStep1Credentials();
    if (_currentStep == 2) return _buildStep2Identity();
    return _buildStep3Desk();
  }

  Widget _buildStep1Credentials() {
    return KeyedSubtree(
      key: const ValueKey(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputField(label: "Email Address", controller: _emailController, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 20),
          _buildInputField(label: "Create Password", controller: _passwordController, isPassword: true),
          const SizedBox(height: 40),
          _buildPrimaryButton("Continue", _nextStep),
        ],
      ),
    );
  }

  Widget _buildStep2Identity() {
    return KeyedSubtree(
      key: const ValueKey(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _buildInputField(label: "First Name", controller: _firstNameController)),
              const SizedBox(width: 16),
              Expanded(child: _buildInputField(label: "Last Name", controller: _lastNameController)),
            ],
          ),
          const SizedBox(height: 20),
          _buildDropdown(label: "Country", value: _selectedCountry, items: ['Rwanda', 'UK'], onChanged: (val) => setState(() => _selectedCountry = val!)),
          const SizedBox(height: 20),
          _buildInputField(
            label: "WhatsApp Number",
            controller: _whatsappController,
            keyboardType: TextInputType.phone,
            prefixText: _countryPrefixes[_selectedCountry], 
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(child: _buildSecondaryButton("Back", _prevStep)),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: _buildPrimaryButton("Continue", _nextStep)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStep3Desk() {
    return KeyedSubtree(
      key: const ValueKey(3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _buildDropdown(label: "I am a...", value: _selectedRole, items: ['student', 'parent'], onChanged: (val) => setState(() => _selectedRole = val!))),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDropdown(
                  label: "Grade Level", 
                  value: _selectedGrade, 
                  items: ['Nursery 1', 'Nursery 2', 'Nursery 3', 'Primary 1', 'Primary 2', 'Primary 3'], 
                  onChanged: (val) => setState(() => _selectedGrade = val!)
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(child: _buildSecondaryButton("Back", _prevStep)),
              const SizedBox(width: 16),
              Expanded(
                flex: 2, 
                child: _isLoading 
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF607C6E))) 
                    : _buildPrimaryButton("Launch My Desk", _handleAuth) 
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3A3631),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSecondaryButton(String text, VoidCallback onPressed) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF3A3631),
          side: const BorderSide(color: Color(0xFFDFD7C7), width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller, bool isPassword = false, String? prefixText, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF7C766C))),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: keyboardType,
          style: const TextStyle(color: Color(0xFF3A3631)),
          decoration: InputDecoration(
            prefixText: prefixText,
            prefixStyle: const TextStyle(color: Color(0xFF3A3631), fontWeight: FontWeight.bold, fontSize: 16),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDFD7C7), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({required String label, required String value, required List<String> items, required void Function(String?) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF7C766C))),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value, // 🛠️ FIX: 'value' deprecated, using 'initialValue' instead!
          isExpanded: true,
          dropdownColor: Colors.white,
          style: const TextStyle(color: Color(0xFF3A3631), fontSize: 16),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}