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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final screenHeight = constraints.maxHeight;

              // Responsive values
              final bool isSmallScreen = screenHeight < 700;
              final bool isVerySmallScreen = screenHeight < 600;

              final double logoSize = screenWidth < 360
                  ? 110
                  : isSmallScreen
                  ? 125
                  : 150;

              final double brandLogoHeight = screenWidth < 360
                  ? 75
                  : isSmallScreen
                  ? 85
                  : 105;

              final double quoteIconSize = isVerySmallScreen ? 32 : 40;

              final double quoteFontSize = screenWidth < 360 ? 15 : 17;

              final double horizontalMargin = screenWidth < 360 ? 18 : 35;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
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
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth < 360 ? 12 : 16,
                                vertical: isSmallScreen ? 18 : 25,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  /// LOGO
                                  Container(
                                    height: logoSize,
                                    width: logoSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF63C5B5),
                                          Color(0xFF2D8C7C),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF2D8C7C,
                                          ).withValues(alpha: .28),
                                          blurRadius: isSmallScreen ? 25 : 35,
                                          spreadRadius: isSmallScreen ? 3 : 5,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          200,
                                        ),
                                        child: Image.asset(
                                          'assets/images/logo_bd.png',
                                          width: logoSize - 2,
                                          height: logoSize - 2,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: isSmallScreen ? 18 : 35),

                                  /// BODMAS EDUCATION LOGO
                                  Image.asset(
                                    'assets/images/LOGO_green_1.png',
                                    height: brandLogoHeight,
                                    width: screenWidth * 0.65,
                                    fit: BoxFit.contain,
                                  ),

                                  SizedBox(height: isSmallScreen ? 12 : 28),

                                  /// QUOTE CARD
                                  Container(
                                    width: double.infinity,
                                    constraints: const BoxConstraints(
                                      maxWidth: 430,
                                    ),
                                    margin: EdgeInsets.symmetric(
                                      horizontal: horizontalMargin,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth < 360 ? 14 : 20,
                                      vertical: isSmallScreen ? 14 : 18,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: .90,
                                      ),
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
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.auto_stories_rounded,
                                          color: const Color(0xFF2D8C7C),
                                          size: quoteIconSize,
                                        ),

                                        SizedBox(
                                          height: isSmallScreen ? 6 : 10,
                                        ),

                                        Text(
                                          "Empowering Students\n"
                                          "Achieving Dreams",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: quoteFontSize,
                                            height: 1.4,
                                            color: const Color(0xFF4E5F5B),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: isSmallScreen ? 25 : 45),

                                  /// LOADING INDICATOR
                                  SizedBox(
                                    width: isVerySmallScreen ? 30 : 36,
                                    height: isVerySmallScreen ? 30 : 36,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 3,
                                      valueColor: AlwaysStoppedAnimation(
                                        Color(0xFF2D8C7C),
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: isSmallScreen ? 10 : 20),

                                  /// LOADING TEXT
                                  Text(
                                    "Loading...",
                                    style: TextStyle(
                                      color: const Color(0xFF5C706B),
                                      fontSize: screenWidth < 360 ? 14 : 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),

                                  SizedBox(height: isSmallScreen ? 20 : 40),

                                  /// PREMIUM ICONS
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: screenWidth < 360 ? 12 : 18,
                                    runSpacing: screenWidth < 360 ? 12 : 18,
                                    children: [
                                      _buildPremiumIcon(
                                        Icons.menu_book_rounded,
                                        const Color(0xFF2D8C7C),
                                      ),
                                      _buildPremiumIcon(
                                        Icons.school_rounded,
                                        const Color(0xFF3B82F6),
                                      ),
                                      _buildPremiumIcon(
                                        Icons.workspace_premium_rounded,
                                        const Color(0xFFF59E0B),
                                      ),
                                      _buildPremiumIcon(
                                        Icons.lightbulb_rounded,
                                        const Color(0xFF10B981),
                                      ),
                                      _buildPremiumIcon(
                                        Icons.emoji_events_rounded,
                                        const Color(0xFFEF4444),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: isSmallScreen ? 20 : 40),

                                  /// VERSION
                                  Text(
                                    "Version $appVersion",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.black45,
                                      fontSize: screenWidth < 360 ? 12 : 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  /// COPYRIGHT
                                  Text(
                                    "© Bodmas Education 2026",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.black38,
                                      fontSize: screenWidth < 360 ? 11 : 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// PREMIUM ICON
  Widget _buildPremiumIcon(IconData icon, Color color) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }
}
