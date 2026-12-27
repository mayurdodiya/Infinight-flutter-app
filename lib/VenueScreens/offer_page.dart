import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../Services/api.dart';
import '../Utils/app_image.dart';
import '../Utils/club_data.dart';
import '../Utils/motion.dart';

class OfferPage extends StatefulWidget {
  final String? venueName;
  final String? venueId;
  const OfferPage({super.key, this.venueName, this.venueId});

  @override
  State<OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends State<OfferPage> {
  final RxInt currentIndex = 0.obs;
  final GlobalKey<FormState> enquiryKey = GlobalKey<FormState>();
  final ShakeController _shakeController = ShakeController();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController guestsController = TextEditingController(text: "25");
  final TextEditingController dateController = TextEditingController(text: "25-8-2026");
  final TextEditingController contactController = TextEditingController();
  final TextEditingController requirementsController = TextEditingController();

  /// Offer packages (Corporate / Group / Birthday ...) served by the backend.
  List<Map<String, String>> offerData = [
    {
      "tabTitle": "Offers",
      "cardTitle": "Loading offers…",
      "cardSubtitle": "",
      "image": "",
    },
  ];
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
      final rows = await Api.offerPackages(venueId: widget.venueId);
      if (!mounted) return;
      if (rows.isEmpty) {
        setState(() {
          offerData = [
            {
              "tabTitle": "Offers",
              "cardTitle": "No offers right now",
              "cardSubtitle": "Send us an enquiry and our team will tailor a package for you.",
              "image": "",
            },
          ];
        });
        return;
      }
      setState(() {
        offerData = rows
            .map((r) => <String, String>{
                  "tabTitle": dstr(r['tabTitle'], 'Offer'),
                  "cardTitle": dstr(r['cardTitle']),
                  "cardSubtitle": dstr(r['cardSubtitle']),
                  "image": dstr(r['image']),
                })
            .toList();
        currentIndex.value = 0;
      });
    } catch (e) {
      if (!mounted) return;
      Get.snackbar('Offers', apiErr(e));
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    guestsController.dispose();
    dateController.dispose();
    contactController.dispose();
    requirementsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime initialDate = DateTime.now().add(const Duration(days: 1));
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.white,
              onPrimary: Colors.black,
              surface: Color(0xff1A1B22),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateController.text =
            "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
      });
    }
  }

  Future<void> _submitEnquiry() async {
    if (_submitting) return;
    if (enquiryKey.currentState?.validate() ?? false) {
      setState(() => _submitting = true);
      try {
        final idx = currentIndex.value < offerData.length ? currentIndex.value : 0;
        await Api.submitEnquiry({
          'name': nameController.text.trim(),
          'guests': guestsController.text.trim(),
          'date': dateController.text.trim(),
          'contact': contactController.text.trim(),
          'requirements': requirementsController.text.trim(),
          'offerType': offerData[idx]["tabTitle"],
          if (widget.venueId != null && widget.venueId!.isNotEmpty) 'venueId': widget.venueId,
          if (widget.venueName != null) 'venueName': widget.venueName,
        });
      } catch (e) {
        if (mounted) {
          setState(() => _submitting = false);
          Get.snackbar('Enquiry', apiErr(e));
        }
        return;
      }
      if (!mounted) return;
      setState(() => _submitting = false);
      showDialog(
        context: context,
        builder: (ctx) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xff15161C).withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xffEFEFEF), Color(0xff8E8F95)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.2),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.black,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    "Enquiry Received!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Thank you, ${nameController.text.trim().isEmpty ? 'Guest' : nameController.text.trim()}! Our events team will reach out to you within 24 hours.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _summaryRow(
                          "Offer Type",
                          offerData[currentIndex.value < offerData.length ? currentIndex.value : 0]["tabTitle"]!,
                        ),
                        const SizedBox(height: 6),
                        _summaryRow(
                          "Guests",
                          guestsController.text.trim(),
                        ),
                        const SizedBox(height: 6),
                        _summaryRow(
                          "Date",
                          dateController.text.trim(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  TapScale(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      Get.back();
                    },
                    child: Container(
                      width: double.infinity,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xffF9F9F9), Color(0xff7A7B7F)],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "Done",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      _shakeController.shake();
    }
  }

  Widget _summaryRow(String title, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 11,
          ),
        ),
        Text(
          val,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/bg2.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.40),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTabBar().entrance(index: 0),
                        const SizedBox(height: 16),
                        Obx(() => _buildOfferHeroCard(currentIndex.value)
                            .heroEntrance(delay: Motion.staggerStep)),
                        const SizedBox(height: 18),
                        ShakeOnError(
                          controller: _shakeController,
                          child: _buildEnquiryCard(),
                        ).heroEntrance(delay: Motion.staggerStep * 2),
                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: Colors.transparent,
              child: TapScale(
                onTap: () {
                  Get.back();
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Text(
            "Offers",
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Obx(
      () => Row(
        children: offerData.asMap().entries.map((entry) {
          int index = entry.key;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == offerData.length - 1 ? 0 : 8),
              child: _buildTabPill(
                title: entry.value["tabTitle"]!,
                isSelected: currentIndex.value == index,
                onTap: () => currentIndex.value = index,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabPill({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: TapScale(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xffF9F9F9),
                          Color(0xff7A7B7F),
                        ],
                      )
                    : null,
                color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfferHeroCard(int index) {
    final offer = offerData[index];
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff1C1D22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TapScale(
              onTap: () {
                Get.to(
                  () => Scaffold(
                    backgroundColor: Colors.black,
                    appBar: AppBar(
                      backgroundColor: Colors.black,
                      leading: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Get.back(),
                      ),
                    ),
                    body: Center(
                      child: InteractiveViewer(
                        child: Hero(
                          tag: offer["image"]!.isEmpty ? UniqueKey() : offer["image"]!,
                          child: AppImage(
                            offer["image"],
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  transition: Transition.fadeIn,
                );
              },
              child: Hero(
                tag: offer["image"]!.isEmpty ? UniqueKey() : offer["image"]!,
                child: AppImage(
                  offer["image"],
                  width: double.infinity,
                  height: 185,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              color: const Color(0xff18191E),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer["cardTitle"]!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    offer["cardSubtitle"]!,
                    style: const TextStyle(
                      color: Color(0xffB3B3B3),
                      fontSize: 11,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnquiryCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Form(
            key: enquiryKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Send an enquiry",
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  "Tell us about your event and the team replies within a day.",
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Color(0xffB3B3B3),
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 14),

                // Name field
                _fieldLabel("Name"),
                const SizedBox(height: 6),
                _buildInput(
                  controller: nameController,
                  hintText: "Your name",
                  keyboardType: TextInputType.text,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                  ],
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return "Please enter your name";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // Guests & Date row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel("Guests"),
                          const SizedBox(height: 6),
                          _buildInput(
                            controller: guestsController,
                            hintText: "25",
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return "Enter guests count";
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel("Date"),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: AbsorbPointer(
                              child: _buildInput(
                                controller: dateController,
                                hintText: "25-8-2026",
                                keyboardType: TextInputType.text,
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return "Select date";
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Email or mobile field
                _fieldLabel("Email or mobile"),
                const SizedBox(height: 6),
                _buildInput(
                  controller: contactController,
                  hintText: "Enter your Email or mobile",
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return "Please enter email or mobile number";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // Requirements field
                _fieldLabel("Requirements"),
                const SizedBox(height: 6),
                _buildInput(
                  controller: requirementsController,
                  hintText: "Occassion, budget, seating...",
                  keyboardType: TextInputType.text,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return "Please describe your requirement";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // Submit button
                TapScale(
                  onTap: _submitEnquiry,
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xffF9F9F9),
                          Color(0xff7A7B7F),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black87,
                            ),
                          )
                        : const Text(
                            'Submit enquiry',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.none,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.none,
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
      ),
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xff6C6E76),
          fontSize: 12,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        errorStyle: const TextStyle(
          color: Color(0xffFF6B6B),
          fontSize: 10.5,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xffFF453A),
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xffFF453A),
            width: 1.2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.20),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Colors.white,
            width: 1.2,
          ),
        ),
      ),
    );
  }
}
