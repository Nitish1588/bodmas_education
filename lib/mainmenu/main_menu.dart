import 'package:bodmas_education/blog/blog_screen.dart';
import 'package:bodmas_education/cutoff/cut_off.dart';
import 'package:bodmas_education/home/home_screen.dart';
import 'package:bodmas_education/meeting/meeting_screen.dart';
import 'package:bodmas_education/notification/notification_screen.dart';
import 'package:bodmas_education/profile/profile_screen.dart';
import 'package:bodmas_education/service/service_screen.dart';
import 'package:flutter/material.dart';
import '../college/screens/college_screen.dart';
import '../floating_social_menu.dart';
import '../login/services/session.dart';
import '../profile/widgets/profile_completion_checker.dart';

class MainMenu extends StatefulWidget {
  final int initialIndex;

  const MainMenu({super.key, this.initialIndex = 0});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }
  Future<void> _checkCollegeProfile() async {
    final token = await Session.getToken();

    if (token == null || token.isEmpty) {
      return;
    }

    await ProfileCompletionChecker.checkAndShowPopup(
      context,
      token,
      onCompleteProfile: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ProfileScreen(),
          ),
        );
      },
    );
  }
  final List<Widget> screens = [
    HomeScreen(),
    ServicesScreen(),
    NotificationScreen(),
    MeetingScreen(),
    CutOffScreen(),
    CollegeScreen(),
    BlogScreen(),
    ProfileScreen(),
    //const Center(child: Text("Profile Screen")),
  ];

  final List<MenuItemModel> menuItems = [
    MenuItemModel(icon: Icons.home, label: "Home"),
    MenuItemModel(icon: Icons.miscellaneous_services, label: "Services"),
    MenuItemModel(icon: Icons.notifications, label: "Notification"),
    MenuItemModel(icon: Icons.video_call, label: "121 session"),
    MenuItemModel(icon: Icons.school, label: "Cut-off"),
    MenuItemModel(icon: Icons.account_balance, label: "Colleges"),
    MenuItemModel(icon: Icons.article, label: "Blog"),
    MenuItemModel(icon: Icons.person, label: "Profile"),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: selectedIndex == 0, // only home can exit
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedIndex != 0) {
          setState(() {
            selectedIndex = 0; // go to home first
          });
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAF9),
        body: Stack(
          children: [
            IndexedStack(index: selectedIndex, children: screens),

            Positioned(right: 8, bottom: 10, child: FloatingSocialMenu()),
          ],
        ),

        bottomNavigationBar: CustomNavBar(
          selectedIndex: selectedIndex,
          items: menuItems,
          onTap: (index) async {
            setState(() {
              selectedIndex = index;
            });

            // College tab
            if (index == 5) {
              await _checkCollegeProfile();
            }
          },

        ),
      ),
    );
  }
}

/// MODEL
class MenuItemModel {
  final IconData icon;
  final String label;

  MenuItemModel({required this.icon, required this.label});
}

/// CUSTOM NAVBAR
class CustomNavBar extends StatelessWidget {
  final int selectedIndex;
  final List<MenuItemModel> items;
  final Function(int) onTap;

  const CustomNavBar({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final ScrollController scrollController = ScrollController();

    return SafeArea(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: width * 0.01),
        padding: EdgeInsets.symmetric(vertical: width * 0.01),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(width * 0.04),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D8C7C).withValues(alpha: 0.10),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Scrollbar(
          controller: scrollController,
          thumbVisibility: true,
          trackVisibility: false,
          thickness: 4,
          radius: const Radius.circular(20),
          child: SingleChildScrollView(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: List.generate(items.length, (index) {
                final isSelected = selectedIndex == index;
                final item = items[index];

                return GestureDetector(
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    margin: EdgeInsets.symmetric(horizontal: 1),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? width * 0.03 : width * 0.03,
                      vertical: width * 0.018,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFE8F8F4), Color(0xFFD4F1EA)],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(width * 0.025),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF63C5B5)
                            : Colors.transparent,
                        width: 1.3,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(
                                  0xFF2D8C7C,
                                ).withValues(alpha: 0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedScale(
                          scale: isSelected ? 1.15 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            item.icon,
                            size: width * 0.06,
                            color: isSelected
                                ? const Color(0xFF2D8C7C)
                                : Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: width * 0.008),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: width * 0.028,
                            color: isSelected
                                ? const Color(0xFF2D8C7C)
                                : Colors.grey.shade600,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
