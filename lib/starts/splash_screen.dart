import 'package:bodmas_education/starts/get_started.dart';
import 'package:flutter/material.dart';
import 'package:bodmas_education/mainmenu/main_menu.dart';
import '../login/services/session.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String appVersion = "";

  @override
  void initState() {
    super.initState();
    // Start authentication check when the splash screen loads
    checkLogin();
    getAppVersion();
  }

  Future<void> getAppVersion() async {
    PackageInfo info = await PackageInfo.fromPlatform();

    setState(() {
      appVersion = info.version;
    });
  }

  /// Checks whether the user is already logged in.
  /// After displaying the splash screen for a few seconds,
  /// the user is redirected to the appropriate screen.
  void checkLogin() async {
    // Keep the splash screen visible for few seconds
    await Future.delayed(const Duration(seconds: 2));

    // Retrieve the saved authentication token
    String? token = await Session.getToken();

    // Stop execution if the widget has been disposed
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      // Load the latest session and user information
      await Session.getToken();
      await Session.getUser();

      if (!mounted) return;

      // User is authenticated → Navigate to the main application
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainMenu()),
      );
    } else {
      // No valid session found → Navigate to the onboarding/login screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const GetStarted()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF7FCFB),
              Color(0xFFEAF8F5),
              Color(0xFFD8F3EC),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 2),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                final opacity = value.clamp(0.0, 1.0);

                return Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        /// LOGO
                        Container(
                          height: 150,
                          width: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF63C5B5), Color(0xFF2D8C7C)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF2D8C7C,
                                ).withValues(alpha: .28),
                                blurRadius: 35,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(200),
                              child: Image.asset(
                                'assets/images/logo_bd.png',
                                width: 148,
                                height: 148,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),

                        /// BODMAS
                        ShaderMask(
                          shaderCallback: (bounds) {
                            return const LinearGradient(
                              colors: [
                                Color(0xFF00897B),
                                Color(0xFF2D8C7C),
                                Color(0xFF6BC9B6),
                              ],
                            ).createShader(bounds);
                          },
                          child: const Text(
                            "BODMAS",
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 4,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        /// EDUCATION
                        const Text(
                          "EDUCATION",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4D6B66),
                            letterSpacing: 8,
                          ),
                        ),

                        const SizedBox(height: 28),

                        /// QUOTE CARD
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 35),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .90),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: const Color(0xFFD7EEE8),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF2D8C7C,
                                ).withValues(alpha: .08),
                                blurRadius: 22,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.auto_stories_rounded,
                                color: Color(0xFF2D8C7C),
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Empowering Students\nAchieving Dreams",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 17,
                                  height: 1.5,
                                  color: Color(0xFF4E5F5B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 45),

                        /// LOADING INDICATOR
                        const SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation(
                              Color(0xFF2D8C7C),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          "Loading...",
                          style: TextStyle(
                            color: Color(0xFF5C706B),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),

                        const SizedBox(height: 40),

                        /// PREMIUM ICONS
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 18,
                          runSpacing: 18,
                          children: const [
                            Icon(
                              Icons.menu_book_rounded,
                              color: Color(0xFF2D8C7C),
                              size: 32,
                            ),
                            Icon(
                              Icons.school_rounded,
                              color: Color(0xFF3B82F6),
                              size: 32,
                            ),
                            Icon(
                              Icons.workspace_premium_rounded,
                              color: Color(0xFFF59E0B),
                              size: 32,
                            ),
                            Icon(
                              Icons.lightbulb_rounded,
                              color: Color(0xFF10B981),
                              size: 32,
                            ),
                            Icon(
                              Icons.emoji_events_rounded,
                              color: Color(0xFFEF4444),
                              size: 32,
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        Text(
                          "Version $appVersion",
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          "© Bodmas Education 2026",
                          style: TextStyle(color: Colors.black38, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
