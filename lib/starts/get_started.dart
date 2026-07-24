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
      "image": "assets/images/get_1.png",
      "title": "Welcome to Bodmas Education",
      "description": "Your go-to app for all your learning needs",
    },
    {
      "image": "assets/images/get_2.png",
      "title": "Structured Content",
      "description":
          "Access study material that is structured to help you succeed",
    },
    {
      "image": "assets/images/get_3.png",
      "title": "It's all about communication",
      "description": "Stay connected 24x7 directly using our app",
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
                        Colors.white.withValues(alpha: .15),
                        Colors.white.withValues(alpha: .35),
                        Colors.white,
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

                                  SizedBox(
                                    height: 370,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12), // Sabhi corners par radius
                                      child: Image.asset(
                                        sliderItems[index]["image"]!,
                                        fit: BoxFit.cover, // Ya BoxFit.contain agar wahi chahiye
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  Text(
                                    sliderItems[index]["title"]!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xff1E3A8A),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 15),
                                    child: Text(
                                      sliderItems[index]["description"]!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.5,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 2),

                        /// Indicator
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            sliderItems.length,
                                (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 10,
                              width: currentIndex == index ? 28 : 10,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: currentIndex == index
                                    ? const LinearGradient(
                                  colors: [
                                    Color(0xff2563EB),
                                    Color(0xff38BDF8),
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

                  /// Button Bottom
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff2563EB),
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
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Get Started",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward,
                              size: 22,
                            ),
                          ],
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
