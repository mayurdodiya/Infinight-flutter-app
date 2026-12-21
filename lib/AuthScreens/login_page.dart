import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:flutter_intl_phone_field/country_picker_dialog.dart';
import 'package:login/AuthScreens/otp_page.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/api_client.dart';

import '../Utils/motion.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final ShakeController _shakeController = ShakeController();

  GlobalKey<FormState> login = GlobalKey();
  String _countryCode = '+91';
  String _number = '';
  bool _loading = false;

  Future<void> _sendOtp() async {
    if (_loading) return;
    if (!login.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await Api.sendOtp(_countryCode, _number);
      if (!mounted) return;
      Get.to(OtpPage(countryCode: _countryCode, phone: _number), transition: Transition.fadeIn);
    } on ApiException catch (e) {
      final msg = e.code == 'USER_NOT_FOUND' ? 'No account found, please register' : e.message;
      Get.snackbar('Login', msg, snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } catch (e) {
      Get.snackbar('Login', 'Something went wrong. Please try again.', snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header Text
              const Text(
                'Welcome',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ).entrance(index: 0),
              const SizedBox(height: 10),
              const Text(
                'Sign In To Access Exclusive Events',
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
                          child: Form(
                            key: login,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Enter Number',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                
                              // TextField
                              IntlPhoneField(
                                // Padding for the flag button
                                dropdownTextStyle: const TextStyle(color: Colors.white),
                                flagsButtonPadding: const EdgeInsets.all(8),
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: const TextStyle(color: Colors.white,fontSize: 14),
                                // Position of the dropdown icon
                                dropdownIconPosition: IconPosition.trailing,

                                decoration: InputDecoration(
                                  counterText: "",
                                  hintText: 'Enter your  Number',
                                  hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.05),
                                  contentPadding: const EdgeInsets.only(
                                    right: 10,
                                    left: 10,
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                // Default country code (India)
                                initialCountryCode: 'IN',
                                // Displays the cursor in the input field
                                showCursor: true,
                                // Shows the dropdown icon for country selection
                                showDropdownIcon: true,
                                pickerDialogStyle: PickerDialogStyle(
                                  backgroundColor:  Color(0xff121212),
                                  countryCodeStyle:  TextStyle(color: Colors.white),
                                  countryNameStyle: const TextStyle(color: Colors.white),
                                  searchFieldInputDecoration: InputDecoration(
                                    hintText: 'Search country',
                                    hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.05),
                                    contentPadding: const EdgeInsets.only(
                                      right: 10,
                                      left: 10,
                                    ),
                                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: BorderSide(
                                        color: Colors.white.withOpacity(0.3),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: const BorderSide(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                onChanged: (phone) {
                                  _number = phone.number;
                                },
                                onCountryChanged: (country) {
                                  _countryCode = '+${country.dialCode}';
                                },
                              ),
                
                               SizedBox(height: Get.width/20),
                
                              // Send OTP Button
                              TapScale(
                                onTap: _sendOtp,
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
                                          'Send OTP',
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
                ),
              ).heroEntrance(delay: Motion.staggerStep * 2),
            ],
          ),
        ),
      ),
    );
  }
}
