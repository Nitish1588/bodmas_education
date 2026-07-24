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
    await Future.delayed(const Duration(seconds: 100));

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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xffEEF8FF),
              Color(0xffDDF4FF),
              Color(0xffE9F7FF),
              Color(0xffF8FCFF),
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
                        /// Logo
                        Container(
                          height: 150,
                          width: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xff5B86E5), Color(0xff36D1DC)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withValues(alpha: .25),
                                blurRadius: 35,
                                spreadRadius: 5,
                              ),
                            ],
                          ),

                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(200),
                              child: Image.asset(
                                'assets/images/Logo.png',
                                width: 148,
                                height: 148,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          // child: const Center(
                          //   child: Image(
                          //     image: AssetImage('assets/images/logo.webp'),
                          //     width: 150,
                          //     height: 80,
                          //   ),
                          // ),
                        ),

                        const SizedBox(height: 35),

                        ShaderMask(
                          shaderCallback: (bounds) {
                            return const LinearGradient(
                              colors: [
                                Color(0xff2F80ED),
                                Color(0xff56CCF2),
                                Color(0xff00C9A7),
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

                        const Text(
                          "EDUCATION",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff4A6FA5),
                            letterSpacing: 8,
                          ),
                        ),

                        const SizedBox(height: 28),

                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 35),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .75),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withValues(alpha: .08),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.auto_stories_rounded,
                                color: Color(0xff2F80ED),
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Empowering Students\nAchieving Dreams",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 17,
                                  height: 1.5,
                                  color: Color(0xff4F5D75),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 45),

                        const SizedBox(
                          width: 34,
                          height: 34,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation(
                              Color(0xff2F80ED),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          "Loading...",
                          style: TextStyle(
                            color: Color(0xff6C7A89),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 40),

                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 18,
                          runSpacing: 18,
                          children: const [
                            Icon(
                              Icons.menu_book_rounded,
                              color: Color(0xff56CCF2),
                              size: 32,
                            ),
                            Icon(
                              Icons.school_rounded,
                              color: Color(0xff2F80ED),
                              size: 32,
                            ),
                            Icon(
                              Icons.workspace_premium_rounded,
                              color: Colors.orange,
                              size: 32,
                            ),
                            Icon(
                              Icons.lightbulb_rounded,
                              color: Colors.amber,
                              size: 32,
                            ),
                            Icon(
                              Icons.emoji_events_rounded,
                              color: Colors.deepOrange,
                              size: 32,
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        // const Text(
                        //   "Version 1.0",
                        //   style: TextStyle(color: Colors.black45, fontSize: 13),
                        // ),

                        Text(
                          "Version $appVersion",
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 13,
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