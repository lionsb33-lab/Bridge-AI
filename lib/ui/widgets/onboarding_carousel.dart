/*
======================================================================
📄 FILE: lib/ui/widgets/onboarding_carousel.dart
🎯 PURPOSE: The auto-scrolling hero carousel for the login/signup page.
🧩 KEY COMPONENTS: 
   - Timer-based automatic PageView.
   - Zen/Nordic aesthetic matching the dashboard.
   - Fixed Flutter 3.22 deprecation warnings.
======================================================================
*/

import 'dart:async';
import 'package:flutter/material.dart';

class OnboardingCarousel extends StatefulWidget {
  const OnboardingCarousel({super.key});

  @override
  State<OnboardingCarousel> createState() => _OnboardingCarouselState();
}

class _OnboardingCarouselState extends State<OnboardingCarousel> {
  final PageController _pageController = PageController(initialPage: 3000);
  int _currentPage = 3000; 
  Timer? _carouselTimer;

  final List<Map<String, String>> _slides = [
    {
      "headline": "Master your national exams.\nUnlock global standards.",
      "quote": "“Bridge AI seamlessly blends 60% of our core national curriculum with 40% Cambridge-level enhancements. It’s exactly what students need to go deeper without losing focus.”",
      "author": "The Ultimate Learning Desk"
    },
    {
      "headline": "An infinite global library,\nright in your pocket.",
      "quote": "“Stop searching for textbooks. Bridge AI grants you instant access to a vast, grade-appropriate library holding millions of books, perfectly curated to accelerate your academic journey.”",
      "author": "The Infinite Vault"
    },
    {
      "headline": "Your personal AI Tutor,\navailable 24/7.",
      "quote": "“Stuck on a Cambridge math concept? Our built-in AI tutor instantly cross-references your current lesson and guides you step-by-step until you master it.”",
      "author": "Next-Gen Mentorship"
    }
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  // 🛠️ FIX: Removed the unused _goToPreviousPage and _goToSpecificDot methods!
  void _startAutoScroll() {
    _carouselTimer?.cancel(); 
    _carouselTimer = Timer.periodic(const Duration(seconds: 6), (Timer timer) {
      _currentPage++;
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage, duration: const Duration(milliseconds: 700), curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _carouselTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7B9A8B), Color(0xFF99B5A6)], // Zen Eucalyptus to Matcha
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(60.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "// Bridge AI",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (int page) => setState(() => _currentPage = page),
              itemBuilder: (context, index) {
                final slide = _slides[index % _slides.length]; 
                return Center(
                  child: SingleChildScrollView( 
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          slide["headline"]!,
                          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, height: 1.1, color: Colors.white),
                        ),
                        const SizedBox(height: 40),
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCFBF9), // Zen paper-white
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              // 🛠️ FIX: Replaced .withOpacity with .withValues
                              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))
                            ]
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(slide["quote"]!, style: const TextStyle(fontSize: 18, color: Color(0xFF3A3631), height: 1.5)),
                              const SizedBox(height: 24),
                              Text(slide["author"]!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF607C6E))),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}