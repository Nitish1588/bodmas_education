import 'package:flutter/material.dart';

class NotificationErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const NotificationErrorState({
    super.key,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 50,
              color: Color(0xFF94A3B8),
            ),

            const SizedBox(height: 14),

            const Text(
              "Unable to load notifications",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Please check your connection and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: onRetry,
              child: const Text(
                "Try Again",
              ),
            ),
          ],
        ),
      ),
    );
  }
}