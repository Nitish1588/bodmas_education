import 'dart:io';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class UpdateService {
  static const bool kTestMode = false;
  static bool _alreadyChecked = false;

  static Future<void> checkForUpdate(BuildContext context) async {
    if (_alreadyChecked) return;
    _alreadyChecked = true;

    if (kTestMode) {
      if (!context.mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            const UpdateDialog(testMode: true, immediateUpdateAllowed: false),
      );
      return;
    }

    if (!Platform.isAndroid) return;

    try {
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (!context.mounted) return;

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => UpdateDialog(
            testMode: false,
            immediateUpdateAllowed: info.immediateUpdateAllowed,
          ),
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}

class UpdateDialog extends StatelessWidget {
  final bool testMode;
  final bool immediateUpdateAllowed;

  const UpdateDialog({
    super.key,
    required this.testMode,
    required this.immediateUpdateAllowed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xff43A047), Color(0xff2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: .35),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.system_update_alt_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              "New Update Available",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              "Update Bodmas Education to enjoy\nbetter performance and new features.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 15,
                height: 1.5,
              ),
            ),


            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2E7D32),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(context);

                  /// TEST MODE
                  if (testMode) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("✅ Update Button Pressed")),
                    );
                    return;
                  }

                  try {
                    if (immediateUpdateAllowed) {
                      await InAppUpdate.performImmediateUpdate();
                    } else {
                      await InAppUpdate.startFlexibleUpdate();
                      await InAppUpdate.completeFlexibleUpdate();
                    }
                  } catch (e) {
                    debugPrint("Update Error: $e");
                  }
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Update Now",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (!immediateUpdateAllowed) ...[
              const SizedBox(height: 5),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  "Later",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
