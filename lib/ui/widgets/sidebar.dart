/*
======================================================================
📄 FILE: lib/ui/widgets/sidebar.dart
🎯 PURPOSE: The main navigation menu for the dashboard.
======================================================================
*/

import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final VoidCallback onLogout;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: const Color(0xFFEBE8E0), // Zen oat color
        border: Border(right: BorderSide(color: Colors.black.withValues(alpha: 0.03))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Text(
              "// Bridge AI",
              style: TextStyle(
                color: Color(0xFF3A3631), 
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildNavItem(Icons.dashboard_rounded, "My Desk", 0),
          _buildNavItem(Icons.library_books_rounded, "Global Library", 1),
          _buildNavItem(Icons.auto_awesome, "AI Tutor", 2),
          _buildNavItem(Icons.analytics_rounded, "Progress", 3),
          
          const Spacer(),
          
          // Logout Button
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFC48B8B).withValues(alpha: 0.15), 
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.logout_rounded, color: Color(0xFFB57070), size: 20),
                    SizedBox(width: 12),
                    Text("Log Out", style: TextStyle(color: Color(0xFFB57070), fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String title, int index) {
    final isSelected = selectedIndex == index;
    return InkWell(
      onTap: () => onItemSelected(index),
      child: Container(
        color: isSelected ? const Color(0xFF7B9A8B).withValues(alpha: 0.12) : Colors.transparent, 
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF607C6E) : const Color(0xFF969085), size: 24),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? const Color(0xFF607C6E) : const Color(0xFF969085),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}