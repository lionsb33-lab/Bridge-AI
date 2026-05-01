/*
======================================================================
📄 FILE: lib/ui/screens/library_screen.dart
🎯 PURPOSE: The Global Library catalog.
🧩 KEY COMPONENTS: 
   - 🛠️ NEW: Clickable book cards routed to BookReaderScreen.
   - Embedded contentChunks for the TTS engine to read.
======================================================================
*/

import 'package:flutter/material.dart';
import 'book_reader_screen.dart'; // 🛠️ IMPORT THE AUDIOBOOK PLAYER

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  // 🛠️ OUR BOOK DATABASE: These hold the chunks that the TTS engine will read!
  final List<Map<String, dynamic>> _books = [
    {
      "title": "P1 Math Foundation",
      "type": "TEXTBOOK",
      "language": "ENG",
      "icon": Icons.calculate_rounded,
      "bgColor": const Color(0xFFF0F4F8), // Light Blue
      "iconColor": const Color(0xFF86A3B8),
      "chunks": [
        "Welcome to Primary 1 Mathematics!",
        "Today we are going to learn about addition. Addition means putting things together.",
        "If you have one apple, and your friend gives you one more apple, how many apples do you have?",
        "You have two apples! One plus one equals two. Great job!"
      ]
    },
    {
      "title": "Imigani y'u Rwanda",
      "type": "STORYBOOK",
      "language": "KIN",
      "icon": Icons.menu_book_rounded,
      "bgColor": const Color(0xFFFFF5F2), // Light Coral
      "iconColor": const Color(0xFFD4A38C),
      "chunks": [
        "Kera habayeho umugabo wari umukire cyane, afite inka n'amasambu.",
        "Umunsi umwe, aza guhura n'umukecuru wamusabye amazi yo kunywa.",
        "Ngo yaramwimye, umukecuru amuvuma kuzahora ashakisha amazi ubuzima bwe bwose."
      ]
    },
    {
      "title": "Local Flora & Fauna",
      "type": "TEXTBOOK",
      "language": "ENG",
      "icon": Icons.park_rounded,
      "bgColor": const Color(0xFFF0F6F2), // Light Green
      "iconColor": const Color(0xFF8EAC9A),
      "chunks": [
        "Rwanda is known as the land of a thousand hills.",
        "Because of the rich volcanic soil and frequent rain, many beautiful plants and animals live here.",
        "One of the most famous animals is the Mountain Gorilla, which lives in the Volcanoes National Park."
      ]
    },
    {
      "title": "Le Petit Prince",
      "type": "STORYBOOK",
      "language": "FRE",
      "icon": Icons.menu_book_rounded,
      "bgColor": const Color(0xFFFDF5F5), // Light Pink
      "iconColor": const Color(0xFFD4A38C),
      "chunks": [
        "Once when I was six years old I saw a magnificent picture in a book, called True Stories from Nature, about the primeval forest.",
        "It was a picture of a boa constrictor in the act of swallowing an animal. Here is a copy of the drawing.",
        "In the book it said: 'Boa constrictors swallow their prey whole, without chewing it. After that they are not able to move, and they sleep through the six months that they need for digestion.'",
        "I pondered deeply, then, over the adventures of the jungle. And after some work with a colored pencil I succeeded in making my first drawing."
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER ---
        const Text("Global Library 📚", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF3A3631))),
        const SizedBox(height: 8),
        const Text("Access textbooks, past papers, and stories from around the world.", style: TextStyle(fontSize: 16, color: Color(0xFF7C766C))),
        const SizedBox(height: 32),

        // --- SEARCH BAR ---
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search for a subject, topic, or book...",
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFB8B2A7)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFFDFD7C7).withValues(alpha: 0.5))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFFDFD7C7).withValues(alpha: 0.5))),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFDFD7C7).withValues(alpha: 0.5))),
              child: const Row(
                children: [
                  Text("All Languages", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3A3631))),
                  SizedBox(width: 8),
                  Icon(Icons.language_rounded, color: Color(0xFF8A795D), size: 20),
                ],
              ),
            )
          ],
        ),
        const SizedBox(height: 24),

        // --- FILTER CHIPS ---
        Row(
          children: [
            _buildFilterChip("All", true),
            _buildFilterChip("Textbook", false),
            _buildFilterChip("Past Paper", false),
            _buildFilterChip("Storybook", false),
          ],
        ),
        const SizedBox(height: 32),

        // --- BOOK GRID ---
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, // 4 books per row
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: 0.75, // Taller cards
            ),
            itemCount: _books.length,
            itemBuilder: (context, index) {
              final book = _books[index];
              return _buildBookCard(book);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF607C6E) : const Color(0xFFEAE5DA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF8A795D),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // 🛠️ THE CLICKABLE CARD WIDGET
  Widget _buildBookCard(Map<String, dynamic> book) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        // 🛠️ THE MAGIC ROUTE: Clicking sends the specific book data to the Reader Screen!
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookReaderScreen(
              bookTitle: book["title"],
              contentChunks: List<String>.from(book["chunks"]),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Half (Colored Image Area)
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: book["bgColor"],
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
                child: Stack(
                  children: [
                    Center(child: Icon(book["icon"], size: 64, color: book["iconColor"])),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Text(book["language"], style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: book["iconColor"])),
                      ),
                    )
                  ],
                ),
              ),
            ),
            // Bottom Half (Text Details)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFF2F0E9), borderRadius: BorderRadius.circular(4)),
                      child: Text(book["type"], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8A795D))),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book["title"],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3A3631)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}