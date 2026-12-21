import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../Services/api.dart';
import '../Services/api_client.dart';
import '../Utils/app_theme.dart';
import '../Utils/club_data.dart';
import '../Utils/motion.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  static const List<String> _tabs = ['Plans', 'Benefits', 'Corporate', 'Diamond'];

  final RxInt _tab = 0.obs;
  final RxInt _selectedPlan = 1.obs; // Gold pre-selected, as in the reference.

  late final PageController _planController =
      PageController(viewportFraction: 0.74, initialPage: 1);

  // Seeded with the bundled data, then replaced by the backend plans/benefits.
  List<Map<String, dynamic>> _plans = List<Map<String, dynamic>>.from(ClubData.plans);
  List<Map<String, String>> _benefits = List<Map<String, String>>.from(ClubData.benefits);
  bool _purchasing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _planController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final plans = await Api.plans();
      if (!mounted) return;
      if (plans.isNotEmpty) {
        final mapped = plans.map((p) {
          final amount = p['amount'];
          return <String, dynamic>{
            'id': (p['id'] ?? p['_id'] ?? '').toString(),
            'name': (p['name'] ?? '').toString(),
            'amount': amount,
            'price': (p['price'] ?? (amount != null ? '₹$amount' : '')).toString(),
            'period': (p['period'] ?? '/ month').toString(),
            'blurb': (p['blurb'] ?? '').toString(),
            'tone': (p['tone'] ?? 'silver').toString(),
            'popular': p['popular'] == true,
            'perks': (p['perks'] is List) ? (p['perks'] as List).map((e) => e.toString()).toList() : <String>[],
          };
        }).toList();
        setState(() {
          _plans = mapped;
          if (_selectedPlan.value >= _plans.length) _selectedPlan.value = _plans.length - 1;
        });
        if (_planController.hasClients) {
          final target = _selectedPlan.value;
          _planController.jumpToPage(target);
        }
      }
    } catch (_) {
      // keep bundled fallback plans
    }
    try {
      final cfg = await Api.appConfig();
      if (!mounted) return;
      final b = cfg['benefits'];
      if (b is List && b.isNotEmpty) {
        setState(() {
          _benefits = b.whereType<Map>().map((e) => <String, String>{
                'title': (e['title'] ?? '').toString(),
                'body': (e['body'] ?? '').toString(),
                'icon': (e['icon'] ?? '').toString(),
              }).toList();
        });
      }
    } catch (_) {}
  }

  Map<String, dynamic> get _activePlan {
    final i = _selectedPlan.value.clamp(0, _plans.length - 1);
    return _plans[i];
  }

  Future<void> _purchase(String planName) async {
    Map<String, dynamic>? plan;
    for (final p in _plans) {
      if (p['name'] == planName) plan = p;
    }
    final id = plan == null ? '' : (plan['id'] ?? '').toString();
    if (plan == null || id.isEmpty) {
      Get.snackbar(
        'Club Pass',
        'Starting $planName checkout…',
        backgroundColor: Colors.black.withOpacity(0.85),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (_purchasing) return;
    _purchasing = true;
    Get.snackbar(
      'Club Pass',
      'Starting $planName checkout…',
      backgroundColor: Colors.black.withOpacity(0.85),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      snackPosition: SnackPosition.BOTTOM,
    );
    try {
      await Api.purchasePlan(id);
      try {
        await Api.profile();
      } catch (_) {}
      Get.snackbar(
        'Club Pass',
        'Welcome to $planName! Your membership is active.',
        backgroundColor: Colors.black.withOpacity(0.85),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiException catch (e) {
      Get.snackbar(
        'Club Pass',
        e.message,
        backgroundColor: Colors.black.withOpacity(0.85),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Club Pass',
        'Payment could not be completed. Please try again.',
        backgroundColor: Colors.black.withOpacity(0.85),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _purchasing = false;
    }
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
      child: Container(
        // Deepen the backdrop so the gold reads as the only bright element.
        color: Colors.black.withOpacity(0.55),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(child: _header()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                    child: Obx(
                      () => SegmentedPills(
                        labels: _tabs,
                        selected: _tab.value,
                        onChanged: (i) => _tab.value = i,
                      ),
                    ).entrance(index: 2),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Obx(
                    () => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey<int>(_tab.value),
                        child: _tabBody(_tab.value),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                      height: MediaQuery.of(context).padding.bottom + 120),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Header — "Club Pass" wordmark + serif italic strapline
  // ------------------------------------------------------------------
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                'Club',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(width: 8),
              GoldText(
                'Pass',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ).entrance(index: 0),
          const SizedBox(height: 10),
          const Text(
            "Become part of the city's most exclusive\nnight community.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 1.45,
              fontStyle: FontStyle.italic,
            ),
          ).entrance(index: 1),
        ],
      ),
    );
  }

  Widget _tabBody(int index) {
    switch (index) {
      case 1:
        return _benefitsOnly();
      case 2:
        return _corporate();
      case 3:
        return _diamond();
      default:
        return _plansBody();
    }
  }

  // ------------------------------------------------------------------
  // Plans tab
  // ------------------------------------------------------------------
  Widget _plansBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
          child: const AccentHeading(lead: 'Subscription', accent: 'plans')
              .entrance(index: 0),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: Get.width * 1.02,
          child: PageView.builder(
            controller: _planController,
            // padEnds must stay true (the default): with it false the last
            // plan's page offset (2 × 0.74vw) exceeds maxScrollExtent
            // (1.22vw), so Diamond could never be scrolled to centre.
            onPageChanged: (i) => _selectedPlan.value = i,
            itemCount: _plans.length,
            itemBuilder: (context, i) {
              return AnimatedBuilder(
                animation: _planController,
                builder: (context, child) {
                  // Neighbouring cards sit slightly back, so the active plan
                  // is unmistakably the focus of the screen.
                  double delta = 0;
                  if (_planController.position.haveDimensions) {
                    delta = (_planController.page ?? 1) - i;
                  } else {
                    delta = 1.0 - i;
                  }
                  final scale = (1 - (delta.abs() * 0.10)).clamp(0.86, 1.0);
                  return Transform.scale(
                    scale: scale,
                    alignment: Alignment.center,
                    child: child,
                  );
                },
                // Long perk lines wrap on narrow phones; scrolling the page
                // content is a safe release valve instead of a RenderFlex
                // overflow stripe.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 8),
                  child: _planCard(_plans[i], i),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Obx(() => _pageDots(_plans.length, _selectedPlan.value)),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Obx(() => _subscribeCta(_activePlan['name'] as String)),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Secure payment via Razorpay · Cancel anytime',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
          child: const AccentHeading(lead: 'Membership', accent: 'benefits'),
        ),
        const SizedBox(height: 14),
        _benefitGrid(),
      ],
    );
  }

  Widget _planCard(Map<String, dynamic> plan, int index) {
    final tone = plan['tone'] as String;
    final isGold = tone == 'gold';
    final isSilver = tone == 'silver';
    final onLight = isGold || isSilver;

    final Color body = onLight ? Colors.black87 : Colors.white;
    final Color muted = onLight ? Colors.black54 : AppTheme.textSecondary;

    final card = Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: isGold
            ? AppTheme.goldGradient
            : isSilver
                ? AppTheme.silverGradient
                : null,
        color: onLight ? null : Colors.white.withOpacity(0.06),
        border: Border.all(
          color: onLight
              ? Colors.white.withOpacity(0.35)
              : Colors.white.withOpacity(0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: isGold
                ? AppTheme.goldCore.withOpacity(0.38)
                : Colors.black.withOpacity(0.45),
            blurRadius: 30,
            spreadRadius: -6,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                isGold
                    ? Icons.workspace_premium_rounded
                    : isSilver
                        ? Icons.bolt_rounded
                        : Icons.diamond_rounded,
                color: body,
                size: 30,
              ),
              const Spacer(),
              if (plan['popular'] == true)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.82),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'MOST POPULAR',
                    style: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            plan['name'] as String,
            style: TextStyle(
              color: body,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                plan['price'] as String,
                style: TextStyle(
                  color: body,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                plan['period'] as String,
                style: TextStyle(color: muted, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            plan['blurb'] as String,
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 18),
          ...List.generate((plan['perks'] as List).length, (p) {
            final perk = (plan['perks'] as List)[p] as String;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Transform.rotate(
                      angle: 0.785398, // 45° — the diamond bullet
                      child: Container(
                        width: 7,
                        height: 7,
                        color: onLight ? Colors.black87 : AppTheme.gold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      perk,
                      style: TextStyle(
                        color: onLight ? Colors.black87 : AppTheme.textSecondary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );

    return TapScale(
      onTap: () {
        _selectedPlan.value = index;
        // The Diamond tab reuses this card outside the PageView, so the
        // controller has no attached view there — driving it would throw.
        if (_planController.hasClients) {
          _planController.animateToPage(
            index,
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
          );
        }
      },
      child: isGold ? GoldSheen(radius: 28, child: card) : card,
    ).heroEntrance(delay: Motion.staggerStep * index);
  }

  Widget _pageDots(int count, int active) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final on = i == active;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: on ? 22 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: on ? AppTheme.gold : Colors.white.withOpacity(0.28),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _subscribeCta(String planName) {
    return TapScale(
      scaleTo: 0.97,
      onTap: () => _purchase(planName),
      child: GoldSheen(
        radius: 32,
        child: Container(
          width: double.infinity,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppTheme.goldButton,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppTheme.goldCore.withOpacity(0.45),
                blurRadius: 26,
                spreadRadius: -2,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Subscribe to $planName',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.black, size: 19),
            ],
          ),
        ),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1,
          end: 1.015,
          duration: 1800.ms,
          curve: Curves.easeInOut,
        );
  }

  // ------------------------------------------------------------------
  // Benefits
  // ------------------------------------------------------------------
  IconData _benefitIcon(String key) {
    switch (key) {
      case 'crown':
        return Icons.workspace_premium_rounded;
      case 'sparkle':
        return Icons.auto_awesome_rounded;
      case 'lock':
        return Icons.lock_outline_rounded;
      default:
        return Icons.graphic_eq_rounded;
    }
  }

  Widget _benefitGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _benefits.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemBuilder: (context, i) {
          final b = _benefits[i];
          return GlassPanel(
            radius: 20,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.gold.withOpacity(0.32)),
                  ),
                  child: Icon(
                    _benefitIcon(b['icon']!),
                    color: AppTheme.gold,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  b['title']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  b['body']!,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ).entrance(index: i);
        },
      ),
    );
  }

  Widget _benefitsOnly() {
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: AccentHeading(lead: 'Everything you', accent: 'unlock'),
          ),
          const SizedBox(height: 16),
          _benefitGrid(),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassPanel(
              radius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.verified_rounded,
                          color: AppTheme.gold, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Every tier includes',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...[
                    'Digital membership card in your wallet',
                    'Zero cover charge on member nights',
                    'Priority support before every weekend',
                    'Cancel or pause your plan anytime',
                  ].map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: AppTheme.gold, size: 15),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              line,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ).entrance(index: 1),
          ),
        ],
      ),
    );
  }

  Widget _corporate() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AccentHeading(lead: 'Corporate', accent: 'memberships'),
          const SizedBox(height: 8),
          const Text(
            'Bulk passes for teams, agencies and brand nights — '
            'billed once, distributed instantly.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          ...[
            {'size': '10 – 25 passes', 'off': '15% off', 'note': 'Startup floor'},
            {'size': '26 – 75 passes', 'off': '25% off', 'note': 'Scale-up'},
            {'size': '75+ passes', 'off': 'Custom', 'note': 'Enterprise'},
          ].toList().asMap().entries.map((e) {
            final tier = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassPanel(
                radius: 20,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tier['size']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            tier['note']!,
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GoldText(
                      tier['off']!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ).entrance(index: e.key),
            );
          }),
          const SizedBox(height: 10),
          _subscribeCta('Corporate'),
        ],
      ),
    );
  }

  Widget _diamond() {
    final diamond = _plans.last;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AccentHeading(lead: 'Diamond', accent: 'circle'),
          const SizedBox(height: 8),
          const Text(
            'Invitation-only. Twelve members a month, no exceptions.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          GlowHalo(
            color: AppTheme.goldCore,
            spread: 34,
            child: _planCard(diamond, _plans.length - 1),
          ),
          const SizedBox(height: 22),
          _subscribeCta('Diamond'),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Applications reviewed within 48 hours',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
