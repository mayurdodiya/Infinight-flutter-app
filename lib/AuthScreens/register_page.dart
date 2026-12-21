import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:flutter_intl_phone_field/country_picker_dialog.dart';
import 'package:get/get.dart';
import 'package:login/AuthScreens/login_page.dart';
import 'package:login/AuthScreens/otp_page.dart';
import 'package:login/HomeScreens/bottom_screen.dart';

import '../HomeScreens/profile_page.dart';
import '../Utils/motion.dart';
import '../Services/api.dart';
import '../Services/api_client.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final ShakeController _shakeController = ShakeController();
  final TextEditingController _dobController = TextEditingController();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _countryCode = '+91';
  String _number = '';
  bool _loading = false;

  GlobalKey<FormState> key = GlobalKey();

  /// Converts the picker text (dd-MM-yyyy) to yyyy-MM-dd; falls back to the raw text.
  String _dobForApi() {
    final raw = _dobController.text.trim();
    final m = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(raw);
    if (m == null) return raw;
    return '${m.group(3)}-${m.group(2)!.padLeft(2, '0')}-${m.group(1)!.padLeft(2, '0')}';
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!key.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await Api.register(
        countryCode: _countryCode,
        phone: _number,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        dob: _dobForApi(),
      );
      if (!mounted) return;
      Get.to(OtpPage(countryCode: _countryCode, phone: _number), transition: Transition.fadeIn);
    } on ApiException catch (e) {
      Get.snackbar('Register', e.message, snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } catch (e) {
      Get.snackbar('Register', 'Something went wrong. Please try again.', snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage("assets/bg2.jpeg"), context);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image container outside the Scaffold so it doesn't squish when keyboard opens
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/bg2.jpeg'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Header Text
                  const Text(
                    'Create Your Account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ).entrance(index: 0),
                  const SizedBox(height: 10),
                   Text(
                    "Join India's 1% nightlife club",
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
                      child: RepaintBoundary(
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
                                key: key,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Name TextField
                                  const Text(
                                    'Name',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  TextFormField(
                                    controller: _nameController,
                                    keyboardType: TextInputType.text,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]'),),
                                    ],
                                    style: const TextStyle(color: Colors.white,fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'Enter your Name',
                                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                      filled: true,
                                      fillColor: Colors.white.withOpacity(0.05),
                                      contentPadding:  EdgeInsets.only(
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
                                    validator: (value) {
                                      if(value!.isEmpty)
                                        {
                                          return "Please enter your name";
                                        }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: Get.width/30),
                                  // Date Of Birth TextField
                                  const Text(
                                    'Date Of Birth',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  TextFormField(
                                    controller: _dobController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      // FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
                                      // LengthLimitingTextInputFormatter(10),
                                      DateInputFormatter(),
                                    ],
                                    style: const TextStyle(color: Colors.white,fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'Enter your Birth date',
                                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                      filled: true,
                                      fillColor: Colors.white.withOpacity(0.05),
                                      contentPadding:  EdgeInsets.only(
                                        right: 10,
                                        left: 10,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.calendar_today, color: Colors.white54),
                                        onPressed: () async {
                                          DateTime? pickedDate = await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now().subtract(const Duration(days: 1)),
                                            firstDate: DateTime(1900),
                                            lastDate: DateTime.now().subtract(const Duration(days: 1)),
                                            builder: (context, child) {
                                              return Theme(
                                                data: ThemeData.dark().copyWith(
                                                  colorScheme: const ColorScheme.dark(
                                                    primary: Colors.white,
                                                    onPrimary: Colors.black,
                                                    surface: Color(0xFF1E1E1E),
                                                    onSurface: Colors.white,
                                                  ),
                                                  dialogBackgroundColor: const Color(0xFF1E1E1E),
                                                ),
                                                child: child!,
                                              );
                                            },
                                          );
                                          if (pickedDate != null) {
                                            String formattedDate = "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
                                            _dobController.text = formattedDate;
                                          }
                                        },
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(30),
                                        borderSide:  BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(30),
                                        borderSide:  BorderSide(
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
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return "Please enter your date of birth";
                                      }

                                      // DD-MM-YYYY
                                      final regex = RegExp(
                                        r'^(0[1-9]|[12][0-9]|3[01])-(0[1-9]|1[0-2])-\d{4}$',
                                      );

                                      if (!regex.hasMatch(value.trim())) {
                                        return "Please enter date as DD-MM-YYYY";
                                      }

                                      // Check actual date
                                      final parts = value.split('-');
                                      final day = int.parse(parts[0]);
                                      final month = int.parse(parts[1]);
                                      final year = int.parse(parts[2]);

                                      final date = DateTime(year, month, day);

                                      if (date.year != year ||
                                          date.month != month ||
                                          date.day != day) {
                                        return "Please enter a valid date";
                                      }

                                      final today = DateTime.now();
                                      final todayDate = DateTime(today.year, today.month, today.day);
                                      if (!date.isBefore(todayDate)) {
                                        return "Only past dates are allowed";
                                      }

                                      return null;
                                    },
                                  ),
                                  SizedBox(height: Get.width/30),

                                  // Email TextField
                                  const Text(
                                    'Email Address',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    style: const TextStyle(color: Colors.white,fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'Enter your Email',
                                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                      filled: true,
                                      fillColor: Colors.white.withOpacity(0.05),
                                      contentPadding:  EdgeInsets.only(
                                        right: 10,
                                        left: 10,
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(30),
                                        borderSide: const BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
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
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Please enter email';
                                      }

                                      if (!RegExp(
                                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                      ).hasMatch(value.trim())) {
                                        return 'Please enter a valid email';
                                      }

                                      return null;
                                    },
                                  ),
                                  SizedBox(height: Get.width/30),

                                  // Number TextField
                                  const Text(
                                    'Your Number',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),

                                  // TextFormField(
                                  //   keyboardType: TextInputType.number,
                                  //   inputFormatters: [
                                  //     FilteringTextInputFormatter.digitsOnly,
                                  //   ],
                                  //   style: const TextStyle(color: Colors.white,fontSize: 14),
                                  //   decoration: InputDecoration(
                                  //     hintText: 'Enter your Number',
                                  //     hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                  //     filled: true,
                                  //     fillColor: Colors.white.withOpacity(0.05),
                                  //     contentPadding:  EdgeInsets.only(
                                  //       right: 10,
                                  //       left: 10,
                                  //     ),
                                  //     errorBorder: OutlineInputBorder(
                                  //       borderRadius: BorderRadius.circular(30),
                                  //       borderSide: const BorderSide(
                                  //         color: Colors.red,
                                  //       ),
                                  //     ),
                                  //     focusedErrorBorder: OutlineInputBorder(
                                  //       borderRadius: BorderRadius.circular(30),
                                  //       borderSide: const BorderSide(
                                  //         color: Colors.red,
                                  //       ),
                                  //     ),
                                  //     enabledBorder: OutlineInputBorder(
                                  //       borderRadius: BorderRadius.circular(30),
                                  //       borderSide: BorderSide(
                                  //         color: Colors.white.withOpacity(0.3),
                                  //       ),
                                  //     ),
                                  //     focusedBorder: OutlineInputBorder(
                                  //       borderRadius: BorderRadius.circular(30),
                                  //       borderSide: const BorderSide(
                                  //         color: Colors.white,
                                  //       ),
                                  //     ),
                                  //   ),
                                  //   validator: (value) {
                                  //     if(value!.isEmpty)
                                  //     {
                                  //       return "Please enter your number";
                                  //     }
                                  //     return null;
                                  //   },
                                  // ),
                                  IntlPhoneField(
                                    // Padding for the flag button
                                    dropdownTextStyle: TextStyle(color: Colors.white),
                                    flagsButtonPadding: const EdgeInsets.all(8),
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: const TextStyle(color: Colors.white,fontSize: 14),
                                    // Position of the dropdown icon
                                    dropdownIconPosition: IconPosition.trailing,

                                    decoration:  InputDecoration(
                                      counterText: "",
                                      fillColor: Colors.white.withOpacity(0.05),
                                      filled: true,
                                      // Label for the input field
                                      hintText: 'Enter your Number',
                                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                      // Border style for the input field
                                      contentPadding:  EdgeInsets.only(
                                        right: 10,
                                        left: 10,
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(30),
                                        borderSide:  BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(30),
                                        borderSide:  BorderSide(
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
                                      backgroundColor: const Color(0xff121212),
                                      countryCodeStyle: const TextStyle(color: Colors.white),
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
                                  // SizedBox(height: Get.width/30),


                                  // SizedBox(height: Get.width/10),


                                  SizedBox(height: Get.width/10),


                                  // Age TextField
                                  // const Text(
                                  //   'Your Age',
                                  //   style: TextStyle(
                                  //     color: Colors.white,
                                  //     fontSize: 12,
                                  //     fontWeight: FontWeight.bold,
                                  //   ),
                                  // ),
                                  // const SizedBox(height: 5),
                                  //
                                  // TextField(
                                  //   keyboardType: TextInputType.number,
                                  //   inputFormatters: [
                                  //     FilteringTextInputFormatter.digitsOnly,
                                  //   ],
                                  //   style: const TextStyle(color: Colors.white,fontSize: 14),
                                  //   decoration: InputDecoration(
                                  //     hintText: 'Enter your Age',
                                  //     hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                  //     filled: true,
                                  //     fillColor: Colors.white.withOpacity(0.05),
                                  //     contentPadding:  EdgeInsets.only(
                                  //       right: 10,
                                  //       left: 10,
                                  //     ),
                                  //
                                  //     enabledBorder: OutlineInputBorder(
                                  //       borderRadius: BorderRadius.circular(30),
                                  //       borderSide: BorderSide(
                                  //         color: Colors.white.withOpacity(0.3),
                                  //       ),
                                  //     ),
                                  //     focusedBorder: OutlineInputBorder(
                                  //       borderRadius: BorderRadius.circular(30),
                                  //       borderSide: const BorderSide(
                                  //         color: Colors.white,
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                  // SizedBox(height: Get.width/15),


                                  // Send OTP Button
                                  TapScale(
                                    onTap: _submit,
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
                                              'Continue',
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
                ),
                ).heroEntrance(delay: Motion.staggerStep * 2),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account?',
                        style: TextStyle(
                          color: Color(0xffB3B3B3),
                          fontSize: 12,
                        ),
                      ),
                      TextButton(onPressed: () {
                        Get.offAll(LoginPage(),transition: Transition.fadeIn);
                      }, child: Text(
                        'Sign in here',
                        style: TextStyle(
                          color: Color(0xffFFFFFF),
                          fontSize: 12,
                        ),
                      ))
                    ],
                  ).entrance(index: 3)
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
}
