import 'package:flutter/material.dart';
import '../mainmenu/main_menu.dart';

class MentorCard extends StatelessWidget {
  const MentorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5F6F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF159A86),
                  size: 22,
                ),
              ),

              const SizedBox(width: 11),

              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Meet Your Mentor",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF202020),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Get expert guidance",
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            "Confused about your career or next step?",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF303030),
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            "Get personalized guidance from experienced "
            "mentors and make confident decisions for your future.",
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Color(0xFF777777),
            ),
          ),

          const SizedBox(height: 12),

          // Features
          Row(
            children: [
              _mentorFeature(Icons.check_circle_outline, "One-on-One Guidance"),
              const SizedBox(width: 14),
              _mentorFeature(Icons.check_circle_outline, "Clear Your Doubts"),
            ],
          ),

          const SizedBox(height: 15),

          // Button
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainMenu(initialIndex: 3),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF159A86),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                "Book a Meeting  →",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mentorFeature(IconData icon, String title) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF159A86), size: 16),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 10.5, color: Color(0xFF555555)),
            ),
          ),
        ],
      ),
    );
  }
}
