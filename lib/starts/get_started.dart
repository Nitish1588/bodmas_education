import 'package:flutter/material.dart';
import '../login/login_screen.dart';
import 'dart:async';

class GetStarted extends StatefulWidget {
  const GetStarted({super.key});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
  final PageController _controller = PageController();
  int currentIndex = 0;
  late Timer _timer;

  // Images and their corresponding text
  final List<Map<String, String>> sliderItems = [
    {
      "image": "assets/images/get_1.webp",
      "title": "India’s No.1 Counsellor",
      "description": "Expert guidance for your academic journey",
    },
    {
      "image": "assets/images/get_2.webp",
      "title": "Medical Admissions",
      "description":
          "Find the right medical college for your career",
    },
    {
      "image": "assets/images/get_3.webp",
      "title": "Engineering Admissions",
      "description": "Explore the right colleges, courses & opportunities",
    },
    {
      "image": "assets/images/get_4.webp",
      "title": "Law & Management",
      "description": "Discover leading colleges and career opportunities",
    },
    {
      "image": "assets/images/get_6.webp",
      "title": "Study Abroad",
      "description": "Explore global universities and study opportunities",
    },
    {
      "image": "assets/images/get_5.webp",
      "title": "Education Loan",
      "description": "Get guidance to finance your education",
    },
    {
      "image": "assets/images/get_7.webp",
      "title": "Bodmas Academy",
      "description": "Learn, prepare and build your future",
    },

  ];

  @override
  void initState() {
    super.initState();

    // Auto-slide every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      int nextPage = currentIndex + 1;
      if (nextPage >= sliderItems.length) {
        nextPage = 0;
      }
      _controller.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Background
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  "assets/images/background_get.png",
                  fit: BoxFit.cover,
                ),

                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: .10),
                        Colors.white.withValues(alpha: .45),
                        const Color(0xFFF8FCFB),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [

                  /// Slider
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        SizedBox(
                          height: 540,
                          child: PageView.builder(
                            controller: _controller,
                            itemCount: sliderItems.length,
                            onPageChanged: (index) {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                            itemBuilder: (context, index) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [

                                  /// IMAGE CARD
                                  Container(
                                    height: 400,
                                    decoration: BoxDecoration(
                                      //color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      // boxShadow: [
                                      //   BoxShadow(
                                      //     color: const Color(0xFF2D8C7C)
                                      //         .withValues(alpha: .10),
                                      //     blurRadius: 20,
                                      //     offset: const Offset(0, 10),
                                      //   ),
                                      // ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Image.asset(
                                        sliderItems[index]["image"]!,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 25),

                                  /// TITLE
                                  Text(
                                    sliderItems[index]["title"]!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D8C7C),
                                    ),
                                  ),

                                  const SizedBox(height: 7),

                                  /// DESCRIPTION
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                    ),
                                    child: Text(
                                      sliderItems[index]["description"]!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.6,
                                        color: Color(0xFF5C706B),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 8),

                        /// INDICATOR
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            sliderItems.length,
                                (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              height: 10,
                              width: currentIndex == index ? 30 : 10,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: currentIndex == index
                                    ? const LinearGradient(
                                  colors: [
                                    Color(0xFF63C5B5),
                                    Color(0xFF2D8C7C),
                                  ],
                                )
                                    : null,
                                color: currentIndex == index
                                    ? null
                                    : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// BUTTON
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF63C5B5),
                              Color(0xFF2D8C7C),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2D8C7C)
                                  .withValues(alpha: .30),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Get Started",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 22),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
