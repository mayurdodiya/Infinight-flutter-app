import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../HomeScreens/bottom_screen.dart';
import '../Utils/motion.dart';
import '../Services/api.dart';
import '../Services/api_client.dart';

class OtpPage extends StatefulWidget {
  final String countryCode;
  final String phone;
  const OtpPage({super.key, this.countryCode = '+91', this.phone = ''});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {

  GlobalKey<FormState> otp = GlobalKey();
  bool _loading = false;

  Future<void> _verify() async {
    if (_loading) return;
    if (!otp.currentState!.validate()) return;
    final code = _otpControllers.map((c) => c.text).join();
    setState(() => _loading = true);
    try {
      await Api.verifyOtp(widget.countryCode, widget.phone, code);
      if (!mounted) return;
      Get.offAll(BottomScreen(), transition: Transition.fadeIn);
    } on ApiException catch (e) {
      Get.snackbar('Verification', e.message, snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } catch (e) {
      Get.snackbar('Verification', 'Something went wrong. Please try again.', snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  final ShakeController _shakeController = ShakeController();
  final List<TextEditingController> _otpControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage("assets/bg2.jpeg"), context);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Prevents the background image from squishing when the keyboard opens
      resizeToAvoidBottomInset: false,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            // Referencing the file exactly as requested
            image: AssetImage('assets/bg2.jpeg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Form(
            key: otp,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header Text
                const Text(
                  'Enter OTP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ).entrance(index: 0),
                const SizedBox(height: 10),
                const Text(
                  'Sign in to access exclusive events',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ).entrance(index: 1),

                const SizedBox(height: 40),

                // Glassmorphism Card container
                ShakeOnError(
                  controller: _shakeController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05), // Translucent effect
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2), // Subtle border
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Enter OTP',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // 4-box OTP Input
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: List.generate(4, (index) {
                                  return SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: TextFormField(
                                      autofocus: index == 0,
                                      controller: _otpControllers[index],
                                      focusNode: _focusNodes[index],
                                      onChanged: (value) {
                                        if (value.isNotEmpty && index < 3) {
                                          FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
                                        } else if (value.isEmpty && index > 0) {
                                          FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
                                        }
                                      },
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      inputFormatters: [
                                        LengthLimitingTextInputFormatter(1),
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.black.withOpacity(0.3),
                                        contentPadding: EdgeInsets.zero,
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white.withOpacity(0.3),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: const BorderSide(
                                            color: Colors.white,
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: const BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: const BorderSide(
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              FormField<String>(
                                validator: (_) {
                                  String currentOtp = _otpControllers.map((c) => c.text).join();
                                  if (currentOtp.length < 4) {
                                    return 'Please enter valid OTP';
                                  }
                                  return null;
                                },
                                builder: (state) {
                                  if (state.hasError) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        state.errorText!,
                                        style: const TextStyle(color: Colors.red, fontSize: 12),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),

                              SizedBox(height: Get.width/20),

                              // Send OTP Button
                              TapScale(
                                onTap: _verify,
                                child: Container(
                                  width: double.infinity,
                                  height: Get.width/9,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xffF9F9F9),
                                        Color(0xff7A7B7F),
                                      ],
                                    ), // Light, slightly opaque background
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  alignment: Alignment.center,
                                  child: _loading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
                                        )
                                      : const Text(
                                          'Verify',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ).heroEntrance(delay: Motion.staggerStep * 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
