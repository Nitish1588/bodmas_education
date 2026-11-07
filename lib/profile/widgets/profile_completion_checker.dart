import 'package:flutter/material.dart';
import '../../login/services/auth_service.dart';

class ProfileCompletionChecker {
  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color lightGreen = Color(0xFFEAF7EA);
  static const Color textDark = Color(0xFF202622);
  static const Color textGrey = Color(0xFF737B75);

  /// Checks profile and shows completion popup
  /// when agree_terms is not true.
  static Future<bool> checkAndShowPopup(
    BuildContext context,
    String token, {
    VoidCallback? onCompleteProfile,
  }) async {
    try {
      final response = await AuthService.getMe(token);

      if (response == null || response["status"] != true) {
        return false;
      }

      final student = response["student"];

      if (student is! Map<String, dynamic>) {
        return false;
      }

      final agreeTerms = student["agree_terms"];

      // Profile already accepted.
      if (agreeTerms == true) {
        return false;
      }

      if (!context.mounted) {
        return false;
      }

      await _showProfilePopup(context, onCompleteProfile: onCompleteProfile);

      return true;
    } catch (e) {
      debugPrint("PROFILE COMPLETION CHECK ERROR: $e");
      return false;
    }
  }

  static Future<void> _showProfilePopup(
    BuildContext context, {
    VoidCallback? onCompleteProfile,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE3E9E5)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ICON
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: lightGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 28,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 13),

                // TITLE
                const Text(
                  "Complete Your Profile",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                  ),
                ),

                const SizedBox(height: 7),

                // DESCRIPTION
                const Text(
                  "Complete your profile to get relevant "
                  "updates and a better experience.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, height: 1.45, color: textGrey),
                ),

                const SizedBox(height: 17),

                // COMPLETE PROFILE
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      onCompleteProfile?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Complete Profile",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 3),

                // MAYBE LATER
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: textGrey,
                    minimumSize: const Size(100, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    "Maybe Later",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
