import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/subscription_page.dart';
import 'package:login/Services/api.dart';
import 'package:login/Utils/motion.dart';

class MyPlanPage extends StatefulWidget {
  const MyPlanPage({super.key});

  @override
  State<MyPlanPage> createState() => _MyPlanPageState();
}

class _MyPlanPageState extends State<MyPlanPage> {
  static const List<String> _fallbackBenefits = [
    "Priority Access to Exclusive Events",
    "VIP Table Reservations",
    "24/7 Concierge Support",
    "Complimentary Drinks at Partner Venues",
    "Networking with Elite Members",
  ];

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  bool _loading = true;
  Map<String, dynamic>? _active;
  List<String> _benefits = _fallbackBenefits;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await Api.mySubscriptions();
      final a = res['active'];
      if (mounted) {
        setState(() => _active = a is Map ? Map<String, dynamic>.from(a) : null);
      }
    } catch (_) {
      // leave as no active plan
    }
    try {
      final cfg = await Api.appConfig();
      final b = cfg['planBenefits'];
      if (b is List && b.isNotEmpty && mounted) {
        setState(() => _benefits = b.map((e) => e.toString()).toList());
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  String _validUntil() {
    final raw = _active?['endsAt'];
    final d = raw == null ? null : DateTime.tryParse(raw.toString())?.toLocal();
    if (d == null) return '';
    return "Valid until ${_months[d.month - 1]} ${d.day}, ${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg2.jpeg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: const Text(
            "My Plan",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlanCard().entrance(index: 0),
              const SizedBox(height: 30),
              const Text(
                "Plan Benefits",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ).entrance(index: 1),
              const SizedBox(height: 16),
              ...List.generate(
                _benefits.length,
                (i) => _buildBenefitRow(_benefits[i]).entrance(index: i + 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard() {
    if (_loading) {
      return Container(
        width: double.infinity,
        height: 200,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: Colors.white),
      );
    }
    final hasPlan = _active != null;
    final planName = hasPlan ? (_active!['planName'] ?? '').toString() : '';
    final validity = hasPlan ? _validUntil() : 'Subscribe to unlock member benefits';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE5C158),
            Color(0xFFD4AF37),
            Color(0xFFB38728),
            Color(0xFF966C1D),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Current Plan",
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (hasPlan)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xffF9F9F9),
                        Color(0xff7A7B7F),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "ACTIVE",
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            hasPlan ? "$planName Member" : "No active plan",
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            validity,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          TapScale(
            onTap: () => Get.to(() => const SubscriptionPage(), transition: Transition.rightToLeft),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xffF9F9F9),
                    Color(0xff7A7B7F),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                hasPlan ? "Upgrade Plan" : "View Plans",
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFBE9D4F).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: Color(0xFFBE9D4F),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
