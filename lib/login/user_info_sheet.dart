import 'package:bodmas_education/login/services/auth_service.dart';
import 'package:bodmas_education/login/services/session.dart';
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';

import '../mainmenu/main_menu.dart';
import 'widgets/custom_text_field.dart';

class UserInfoSheet extends StatefulWidget {
  final String phone;

  const UserInfoSheet({
    super.key,
    required this.phone,
  });

  @override
  State<UserInfoSheet> createState() => _UserInfoSheetState();
}

class _UserInfoSheetState extends State<UserInfoSheet> {
  late TextEditingController nameController;
  late TextEditingController emailController;

  // Course Types
  List<Map<String, dynamic>> courseTypes = [];

  int? selectedCourseTypeId;

  bool isLoadingCourses = true;
  bool isRegistering = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController();
    emailController = TextEditingController();

    loadCourseTypes();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();

    super.dispose();
  }

  // =========================
  // LOAD COURSE TYPES
  // =========================
  Future<void> loadCourseTypes() async {
    setState(() {
      isLoadingCourses = true;
    });

    final result = await AuthService.getCourseTypes();

    if (!mounted) return;

    setState(() {
      courseTypes = result;
      isLoadingCourses = false;
    });

    if (result.isEmpty) {
      AppSnackBar.show(
        context,
        message: "Unable to load course types",
        type: SnackBarType.error,
      );
    }
  }

  // =========================
  // REGISTER USER
  // =========================
  Future<void> registerUser() async {
    if (isRegistering) return;

    final String name = nameController.text.trim();
    final String email = emailController.text.trim();

    // Name validation
    if (name.isEmpty) {
      AppSnackBar.show(
        context,
        message: "Enter name",
        type: SnackBarType.warning,
      );
      return;
    }

    // Email validation
    if (email.isEmpty ||
        !RegExp(
          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
        ).hasMatch(email)) {
      AppSnackBar.show(
        context,
        message: "Enter valid email",
        type: SnackBarType.error,
      );
      return;
    }

    // Course validation
    if (selectedCourseTypeId == null) {
      AppSnackBar.show(
        context,
        message: "Please select course type",
        type: SnackBarType.warning,
      );
      return;
    }

    setState(() {
      isRegistering = true;
    });

    try {
      final res = await AuthService.register(
        widget.phone,
        name,
        email,
        selectedCourseTypeId!,
      );

      if (!mounted) return;

      if (res != null && res["status"] == true) {
        final String token = res["token"];

        // Save token
        await Session.saveToken(token);

        // Get latest user data
        final me = await AuthService.getMe(token);

        if (me != null && me["student"] != null) {
          await Session.saveUser(me["student"]);
        } else if (res["student"] != null) {
          await Session.saveUser(res["student"]);
        }

        if (!mounted) return;

        AppSnackBar.show(
          context,
          message: "Registration Successfully",
          type: SnackBarType.success,
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => MainMenu(),
          ),
              (route) => false,
        );
      } else {
        String message = "Registration failed";

        if (res != null && res["message"] != null) {
          message = res["message"].toString();
        }

        AppSnackBar.show(
          context,
          message: message,
          type: SnackBarType.error,
        );
      }
    } catch (e) {
      if (!mounted) return;

      AppSnackBar.show(
        context,
        message: "Something went wrong",
        type: SnackBarType.error,
      );

      print("REGISTER ERROR: $e");
    } finally {
      if (mounted) {
        setState(() {
          isRegistering = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(

        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(

            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Enter Details",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 1.1,
                ),
              ),

              const SizedBox(height: 15),

              // =========================
              // NAME
              // =========================
              CustomTextField(
                controller: nameController,
                label: "Name",
                hint: "Enter your name",
                icon: Icons.person,
              ),

              const SizedBox(height: 10),

              // =========================
              // EMAIL
              // =========================
              CustomTextField(
                controller: emailController,
                label: "Email",
                hint: "Enter your email",
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 10),

              // =========================
              // COURSE TYPE
              // =========================

              CustomDropdown(
                value: selectedCourseTypeId,
                label: "Course Type",
                hint: "Select course type",
                icon: Icons.menu_book,
                isLoading: isLoadingCourses,
                loadingText: "Loading course types...",

                items: courseTypes.map((course) {
                  final int id = course["id"];
                  final String name = course["name"];

                  return DropdownMenuItem<int>(
                    value: id,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                      ),
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF333333),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  );
                }).toList(),

                onChanged: courseTypes.isEmpty
                    ? null
                    : (value) {
                  setState(() {
                    selectedCourseTypeId = value;
                  });
                },
              ),


              const SizedBox(height: 15),

              // =========================
              // CONTINUE BUTTON
              // =========================
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6B5A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isRegistering || isLoadingCourses
                      ? null
                      : registerUser,
                  child: isRegistering
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    "Continue",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}