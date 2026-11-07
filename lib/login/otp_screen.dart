import 'dart:async';

import 'package:bodmas_education/login/services/auth_service.dart';
import 'package:bodmas_education/login/services/session.dart';
import 'package:bodmas_education/login/user_info_sheet.dart';
import 'package:bodmas_education/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';

import '../mainmenu/main_menu.dart';
import 'widgets/custom_text_field.dart';

class OTPScreen extends StatefulWidget {
  final String phone;

  const OTPScreen({super.key, required this.phone});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  late TextEditingController otpController;

  /// -------------------------
  /// RESEND OTP TIMER
  /// -------------------------
  Timer? _timer;
  int _seconds = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();

    otpController = TextEditingController();
    startTimer();
  }

  @override
  void dispose() {
    otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  /// -------------------------
  /// 30 SECOND TIMER
  /// -------------------------
  void startTimer() {
    _timer?.cancel();

    setState(() {
      _seconds = 30;
      _canResend = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();

        if (mounted) {
          setState(() {
            _canResend = true;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _seconds--;
          });
        }
      }
    });
  }

  /// -------------------------
  /// RESEND OTP
  /// -------------------------
  Future<void> resendOtp() async {
    var success = await AuthService.sendOtp(widget.phone);

    if (success) {
      AppSnackBar.show(
        context,
        message: "OTP Sent Successfully",
        type: SnackBarType.success,
      );

      startTimer();
    } else {
      AppSnackBar.show(
        context,
        message: "Failed to Send OTP",
        type: SnackBarType.error,
      );
    }
  }

  /// -------------------------
  /// VERIFY OTP
  /// -------------------------
  Future<void> verifyOtp() async {
    String otp = otpController.text.trim();

    if (otp.isEmpty) {
      AppSnackBar.show(
        context,
        message: "Enter OTP",
        type: SnackBarType.warning,
      );
      return;
    }

    if (otp.length != 6) {
      AppSnackBar.show(
        context,
        message: "Please enter 6-digit OTP",
        type: SnackBarType.error,
      );
      return;
    }

    var res = await AuthService.verifyOtp(widget.phone, otp);

    if (res == null) {
      AppSnackBar.show(
        context,
        message: "Server Error",
        type: SnackBarType.error,
      );

      return;
    }

    if (res["status"] != true) {
      AppSnackBar.show(
        context,
        message: "Invalid OTP",
        type: SnackBarType.error,
      );

      return;
    }

    String type = res["type"];

    print("TYPE : $type");

    /// ==========================
    /// EXISTING USER
    /// ==========================
    if (type == "login") {
      String token = res["token"];

      await Session.saveToken(token);

      var me = await AuthService.getMe(token);

      if (me != null && me["student"] != null) {
        await Session.saveUser(me["student"]);
      }

      if (!mounted) return;

      AppSnackBar.show(
        context,
        message: "Login Successfully",
        type: SnackBarType.success,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => MainMenu()),
        (route) => false,
      );
    }
    /// ==========================
    /// NEW USER
    /// ==========================
    else if (type == "register") {
      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => UserInfoSheet(
          phone: widget.phone,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),

      appBar: AppBar(title: const Text("OTP Verification")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            Text(
              "OTP sent to ${widget.phone}",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            CustomTextField(
              controller: otpController,
              label: "Enter 6-digit OTP",
              hint: "Enter OTP",
              icon: Icons.lock,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 5),

            /// -------------------------
            /// RESEND OTP UI
            /// -------------------------
            SizedBox(
              height: 36,
              child: Center(
                child: _canResend
                    ? TextButton(
                        onPressed: resendOtp,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          "Resend OTP",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    : Text(
                        "Resend OTP in ${_seconds}s",
                        style: const TextStyle(color: Colors.grey),
                      ),
              ),
            ),

            const SizedBox(height: 5),

            SizedBox(
              width: double.infinity,
              height: 45,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F6B5A),
                  foregroundColor: Colors.white,
                ),

                onPressed: verifyOtp,

                child: const Text("Verify OTP"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
