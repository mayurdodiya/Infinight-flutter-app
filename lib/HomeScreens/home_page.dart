import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:login/Controller/bottom_nav_controller.dart';
import 'package:login/Controller/video_controller.dart';
import 'package:login/HomeScreens/explore_page.dart';
import 'package:login/HomeScreens/profile_page.dart';
import 'package:login/HomeScreens/social_page.dart';
import 'package:login/HomeScreens/subscription_page.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/session.dart';
import 'package:login/VenueScreens/venue_data_page.dart';
import 'package:login/main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../Controller/notification_controller.dart';
import '../Utils/app_image.dart';
import '../Utils/user_avatar.dart';
import '../Utils/app_theme.dart';
import '../Utils/club_data.dart';
import '../Utils/motion.dart';
import 'notification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with RouteAware, WidgetsBindingObserver {
  late final VideoController controller;
  final NotificationController notificationController =
      Get.put(NotificationController());

  bool _isVisible = true;

  final RxString searchQuery = ''.obs;
  final RxInt offerIndex = 0.obs;
  final RxSet<int> savedNearby = <int>{}.obs;

  // ---- backend data -------------------------------------------------------
  // View-models keep the exact keys the card builders below already read.
  List<Map<String, String>> _offers = [];
  List<Map<String, String>> _trending = [];
  List<Map<String, String>> _near = [];
  final Map<String, Map<String, dynamic>> _raw = {};
  List<String> _ticker = AppConfigCache.ticker;
  bool _loading = true;
  List<Map<String, dynamic>> _posts = [];

  static String _money(dynamic v) {
    final n = v is num ? v.round() : int.tryParse('$v');
    if (n == null) return '';
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '₹$buf';
  }

  String get _firstName {
    final n = dstr(Session.user?['name']).trim();
    return n.isEmpty ? 'there' : n.split(' ').first;
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadOffers(), _loadVenues(), _loadConfig(), _loadPosts()]);
    if (mounted) setState(() => _loading = false);
  }

  /// Latest real posts for the "Popular social feeds" section.
  Future<void> _loadPosts() async {
    try {
      final res = await Api.feed(page: 1, limit: 3);
      if (!mounted) return;
      final rows = (res['data'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      setState(() => _posts = rows);
    } catch (_) {
      // Quiet: the venue request already reports connectivity problems.
    }
  }

  static int _n(dynamic v) => v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

  Future<void> _loadConfig() async {
    await AppConfigCache.load();
    if (mounted) setState(() => _ticker = AppConfigCache.ticker);
  }

  Future<void> _loadOffers() async {
    try {
      final rows = await Api.offers();
      if (!mounted) return;
      setState(() {
        _offers = rows
            .map((o) => <String, String>{
                  'title': dstr(o['title']),
                  'subtitle': dstr(o['subtitle']),
                  'code': dstr(o['code']),
                  'venue': dstr(o['venueLabel']),
                  'venueId': dstr(o['venue']),
                  'date': dstr(o['dateLabel']),
                  'image': dstr(o['image']),
                  'tag': dstr(o['tag']),
                })
            .toList();
        if (offerIndex.value >= _offers.length) offerIndex.value = 0;
      });
    } catch (_) {
      // The venue request reports connectivity problems; keep this quiet.
    }
  }

  Future<void> _loadVenues() async {
    try {
      final results = await Future.wait([
        Api.venues(sort: 'trending', limit: 10),
        Api.venues(sort: 'distance', limit: 20),
      ]);
      if (!mounted) return;
      final trending = results[0];
      final near = results[1];
      for (final v in [...trending, ...near]) {
        _raw[dstr(v['id'])] = v;
      }
      setState(() {
        _trending = trending
            .map((v) => <String, String>{
                  'id': dstr(v['id']),
                  'name': dstr(v['name']),
                  'sub': dstr(v['location']),
                  'image': dstr(v['image']),
                  'rating': dstr(v['rating'], '-'),
                  'going': dstr(v['going']),
                })
            .toList();
        _near = near.map((v) {
          final dist = dstr(v['distance']);
          final loc = dstr(v['location']);
          return <String, String>{
            'id': dstr(v['id']),
            'name': dstr(v['name']),
            'sub': dist.isEmpty ? loc : '$loc · $dist',
            'image': dstr(v['image']),
            'price': _money(v['priceForTwo']).isNotEmpty
                ? _money(v['priceForTwo'])
                : dstr(v['price']),
            'rating': dstr(v['rating'], '-'),
            'status': dstr(v['status']),
            'slots': dstr(v['slots']),
          };
        }).toList();
        savedNearby
          ..clear()
          ..addAll([
            for (int i = 0; i < near.length; i++)
              if (near[i]['wishlisted'] == true) i
          ]);
      });
    } catch (e) {
      if (mounted) Get.snackbar('Venues', apiErr(e));
    }
  }

  Future<void> _toggleNearSaved(int i) async {
    if (i >= _near.length) return;
    final id = _near[i]['id'] ?? '';
    if (id.isEmpty) return;
    final was = savedNearby.contains(i);
    if (was) {
      savedNearby.remove(i);
    } else {
      savedNearby.add(i);
    }
    try {
      final res = await Api.toggleWishlist('venue', id);
      if (!mounted) return;
      if (res['wishlisted'] == true) {
        savedNearby.add(i);
      } else {
        savedNearby.remove(i);
      }
      _raw[id]?['wishlisted'] = res['wishlisted'] == true;
    } catch (e) {
      if (!mounted) return;
      if (was) {
        savedNearby.add(i);
      } else {
        savedNearby.remove(i);
      }
      Get.snackbar('Wishlist', apiErr(e));
    }
  }

  Widget _loadingBlock() => _loading
      ? const SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
        )
      : const SizedBox.shrink();

  @override
  void initState() {
    super.initState();
    _loadAll();
    controller = Get.isRegistered<VideoController>()
        ? Get.find<VideoController>()
        : Get.put(VideoController());
    WidgetsBinding.instance.addObserver(this);
    if (controller.isInitialized.value && controller.videoController != null) {
      controller.playVideo();
    } else if (!controller.hasError.value) {
      controller.initializePlayer();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    if (Get.isRegistered<VideoController>()) {
      Get.delete<VideoController>();
    }
    super.dispose();
  }

  @override
  void didPushNext() => controller.pauseVideo();

  @override
  void didPopNext() {
    controller.initializePlayer();
    _loadVenues();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (Get.isRegistered<BottomNavController>() &&
          Get.find<BottomNavController>().selectedIndex.value == 0) {
        controller.playVideo();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      controller.pauseVideo();
    }
  }

  void _goToTab(int index, Widget fallback) {
    if (Get.isRegistered<BottomNavController>()) {
      Get.find<BottomNavController>().changeTab(index);
    } else {
      Get.to(() => fallback);
    }
  }

  Future<void> _openVenueFromMap(Map<String, String> v, String tag) async {
    final raw = _raw[v['id'] ?? ''];
    if (raw == null) return;
    controller.pauseVideo();
    await openVenuePage(raw, tag: tag);
    if (mounted) controller.initializePlayer();
  }

  Future<void> _openOffer(Map<String, String> o) async {
    final id = o['venueId'] ?? '';
    if (id.isEmpty) {
      // Offer applies to every partner venue — send them to the venue deck.
      _goToTab(1, const ExplorePage());
      return;
    }
    controller.pauseVideo();
    await openVenuePage(
      {
        'id': id,
        'name': o['title'],
        'location': o['venue'],
        'image': o['image'],
      },
      tag: 'EXCLUSIVE OFFER',
    );
    if (mounted) controller.initializePlayer();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/bg2.jpeg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            color: Colors.black.withOpacity(0.45),
            child: RefreshIndicator(
              color: Colors.black,
              backgroundColor: AppTheme.gold,
              onRefresh: _loadAll,
              child: NotificationListener<UserScrollNotification>(
                onNotification: (notification) {
                  final ScrollDirection direction = notification.direction;
                  if (direction == ScrollDirection.reverse && _isVisible) {
                    setState(() => _isVisible = false);
                  } else if (direction == ScrollDirection.forward &&
                      !_isVisible) {
                    setState(() => _isVisible = true);
                  }
                  return true;
                },
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _greetingBar(),
                      _headline(),
                      // Search bar hidden on request (the _searchRow() widget is kept below, unchanged).
                      // _searchRow(),
                      const SizedBox(height: 20),
                      _clubPassCard(),
                      const SizedBox(height: 26),
                      LiveTicker(
                        key: ValueKey(_ticker.join('|')),
                        messages: _ticker,
                      ).entrance(index: 4),
                      const SizedBox(height: 22),
                      _offersBanner(),
                      const SizedBox(height: 26),
                      _trendingSection(),
                      const SizedBox(height: 26),
                      _nearYouSection(),
                      const SizedBox(height: 26),
                      _socialFeedSection(),
                      const SizedBox(height: 18),
                      _joinUsCard(),
                      // Clear the extendBody bottom bar (inset + 12 + 70).
                      SizedBox(
                          height:
                              MediaQuery.of(context).padding.bottom + 110),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: _supportFab(),
      ),
    );
  }

  // ------------------------------------------------------------------
  // 1 · Greeting bar
  // ------------------------------------------------------------------
  Widget _greetingBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          TapScale(
            onTap: () => openMyStatus(), // my status (add one when I have none)
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.goldGradient,
              ),
              child: UserAvatar(
                radius: 22,
                src: dstr(Session.user?['avatar']),
                name: dstr(Session.user?['name'], dstr(Session.user?['username'])),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello $_firstName!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                // Only shown when the user has added a location in Edit Profile (no default for anyone).
                ValueListenableBuilder<int>(
                  valueListenable: Session.changes,
                  builder: (context, _, __) {
                    final loc = dstr(Session.user?['location']).trim();
                    if (loc.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppTheme.gold, size: 13),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              loc,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          TapScale(
            onTap: () => Get.to(() => const NotificationPage()),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
                border: Border.all(color: Colors.white.withOpacity(0.18)),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none,
                      color: Colors.white, size: 21),
                  Obx(() {
                    if (notificationController.unreadCount <= 0) {
                      return const SizedBox.shrink();
                    }
                    // The pulse must live INSIDE Positioned: an Animate
                    // wrapper outside it would insert a RenderObject between
                    // Positioned and the Stack and trip the
                    // "Incorrect use of ParentDataWidget" assertion.
                    return Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        constraints: const BoxConstraints(
                          minWidth: 13,
                          minHeight: 13,
                        ),
                        decoration: const BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            notificationController.unreadCount > 9
                                ? '9+'
                                : '${notificationController.unreadCount}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scaleXY(begin: 1, end: 1.18, duration: 900.ms),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ).entrance(index: 0),
    );
  }

  // ------------------------------------------------------------------
  // 2 · Headline
  // ------------------------------------------------------------------
  Widget _headline() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Discover',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ).entrance(index: 1),
          Row(
            children: [
              const Text(
                'what ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              GoldText(
                'moves you',
                style: const TextStyle(
                  fontSize: 32,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ],
          ).entrance(index: 2),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // 3 · Search + filter
  // ------------------------------------------------------------------
  Widget _searchRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: GlassPanel(
              radius: 28,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded,
                      color: AppTheme.textSecondary, size: 19),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => searchQuery.value = v,
                      onSubmitted: (_) => _goToTab(1, const ExplorePage()),
                      style:
                          const TextStyle(color: Colors.white, fontSize: 13),
                      cursorColor: AppTheme.gold,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                        hintText: 'Search events, artists, venues…',
                        hintStyle:
                            TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          TapScale(
            onTap: () => _goToTab(1, const ExplorePage()),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.goldGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.goldCore.withOpacity(0.45),
                    blurRadius: 20,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: const Icon(Icons.tune_rounded,
                  color: Colors.black, size: 21),
            ),
          ),
        ],
      ).entrance(index: 3),
    );
  }

  // ------------------------------------------------------------------
  // 4 · Offers banner
  // ------------------------------------------------------------------
  Widget _offersBanner() {
    if (_offers.isEmpty) return _loadingBlock();
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: _offers.length,
          options: CarouselOptions(
            height: Get.width * 0.92,
            viewportFraction: 0.86,
            enlargeCenterPage: true,
            enlargeFactor: 0.18,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayCurve: Curves.easeOutCubic,
            onPageChanged: (i, _) => offerIndex.value = i,
          ),
          itemBuilder: (context, i, _) {
            final o = _offers[i];
            return TapScale(
              scaleTo: 0.98,
              onTap: () => _openOffer(o),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.55),
                      blurRadius: 26,
                      spreadRadius: -6,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppImage(
                        o['image'],
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                      DecoratedBox(
                        decoration:
                            BoxDecoration(gradient: AppTheme.posterScrim()),
                      ),

                      // Date block, top-left
                      Positioned(
                        top: 14,
                        left: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppTheme.gold.withOpacity(0.5)),
                          ),
                          child: Text(
                            o['date']!,
                            style: const TextStyle(
                              color: AppTheme.gold,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),

                      // Urgency tag, top-right
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: AppTheme.goldGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            o['tag']!,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .fadeIn(duration: 1200.ms)
                            .then()
                            .shimmer(
                                duration: 1400.ms,
                                color: Colors.white.withOpacity(0.7)),
                      ),

                      // Copy + CTA
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              o['title']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              o['subtitle']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                // "View Offer" instead of "Book Now" — the
                                // whole card already opens the offer's
                                // details on tap, and there is no separate
                                // booking/checkout flow to promise here.
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.goldButton,
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View Offer',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_rounded,
                                          color: Colors.black, size: 14),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.25)),
                                  ),
                                  child: Text(
                                    'CODE ${o['code']}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ).heroEntrance(delay: Motion.staggerStep * 2),
        const SizedBox(height: 12),
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_offers.length, (i) {
              final on = i == offerIndex.value;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: on ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: on ? AppTheme.gold : Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 5 · Trending Tonight
  // ------------------------------------------------------------------
  Widget _trendingSection() {
    if (_trending.isEmpty) return _loadingBlock();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          lead: 'Trending',
          accent: 'tonight',
          actionLabel: 'See all',
          onAction: () => _goToTab(1, const ExplorePage()),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: Get.width * 0.46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _trending.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final t = _trending[i];
              return TapScale(
                onTap: () => _openVenueFromMap(t, 'TRENDING TONIGHT'),
                child: SizedBox(
                  width: Get.width * 0.36,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppImage(
                          t['image'],
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppTheme.posterScrim(strength: 0.95),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    color: AppTheme.gold, size: 11),
                                const SizedBox(width: 2),
                                Text(
                                  t['rating']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                t['name']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t['sub']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(Icons.local_fire_department_rounded,
                                      color: AppTheme.gold, size: 11),
                                  const SizedBox(width: 3),
                                  Text(
                                    t['going']!,
                                    style: const TextStyle(
                                      color: AppTheme.gold,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).entrance(index: i.clamp(0, 5));
            },
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 6 · Club Pass (subscription) card — keeps the intro video alive
  // ------------------------------------------------------------------
  Widget _clubPassCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      // Ambient gold bloom under the card so the hero offer separates from
      // the flat black page instead of sitting flush with it.
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppTheme.goldCore.withOpacity(0.20),
              blurRadius: 38,
              spreadRadius: -12,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: GlassPanel(
        radius: 26,
        opacity: 0.07,
        borderColor: AppTheme.gold.withOpacity(0.48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: AppTheme.gold.withOpacity(0.45)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.workspace_premium_rounded,
                            color: AppTheme.gold, size: 12),
                        SizedBox(width: 5),
                        Text(
                          'CLUB PASS',
                          style: TextStyle(
                            color: AppTheme.gold,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'from ₹999/mo',
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 20,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Colors.white,
                            ),
                            children: [
                              TextSpan(text: "India's 1st "),
                              TextSpan(
                                text: 'exclusive',
                                style: TextStyle(
                                  color: AppTheme.gold,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              TextSpan(text: '\nnightlife membership'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Skip every queue. Own every night.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Intro video — preserved from the previous home screen
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Obx(() {
                  if (controller.isInitialized.value &&
                      controller.videoController != null) {
                    return SizedBox(
                      height: Get.width * 0.46,
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox(
                          width: controller.videoController!.value.size.width,
                          height: controller.videoController!.value.size.height,
                          child: VideoPlayer(controller.videoController!),
                        ),
                      ),
                    );
                  }
                  if (controller.hasError.value) {
                    return SizedBox(
                      height: Get.width * 0.46,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(ClubData.posters[2], fit: BoxFit.cover),
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: TapScale(
                              onTap: controller.initializePlayer,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.65),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.25)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.refresh,
                                        color: Colors.white, size: 14),
                                    SizedBox(width: 4),
                                    Text('Retry',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Container(
                    height: Get.width * 0.46,
                    color: const Color(0xFF161616),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.gold,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                      child:
                          _perkChip(Icons.local_bar_rounded, 'VIP Access')),
                  _perkDivider(),
                  Expanded(
                      child: _perkChip(
                          Icons.celebration_rounded, 'Private Events')),
                  _perkDivider(),
                  Expanded(
                      child:
                          _perkChip(Icons.diamond_rounded, 'Luxury Perks')),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Social proof: a membership sells on who is already inside.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 74,
                    height: 26,
                    child: Stack(
                      children: List.generate(3, (a) {
                        return Positioned(
                          left: a * 20.0,
                          child: Container(
                            padding: const EdgeInsets.all(1.5),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppTheme.goldGradient,
                            ),
                            child: CircleAvatar(
                              radius: 11,
                              backgroundImage:
                                  AssetImage(ClubData.posters[a + 4]),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      '2,400+ members joined this month',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TapScale(
                scaleTo: 0.97,
                onTap: () => _goToTab(2, const SubscriptionPage()),
                child: GoldSheen(
                  radius: 28,
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldButton,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.goldCore.withOpacity(0.42),
                          blurRadius: 22,
                          spreadRadius: -3,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Join the Elite Club',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded,
                            color: Colors.black, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ).heroEntrance(delay: Motion.staggerStep * 3),
    );
  }

  Widget _perkDivider() => Container(
        width: 1,
        height: 34,
        color: Colors.white.withOpacity(0.10),
      );

  Widget _perkChip(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.gold.withOpacity(0.3)),
          ),
          child: Icon(icon, color: AppTheme.gold, size: 18),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 7 · Don't miss (admin-curated "Near you" list)
  // ------------------------------------------------------------------
  Widget _nearYouSection() {
    if (_near.isEmpty) return _loadingBlock();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          lead: "Don't",
          accent: 'miss',
          actionLabel: 'See all',
          onAction: () => _goToTab(1, const ExplorePage()),
        ),
        const SizedBox(height: 14),
        ...List.generate(_near.length, (i) {
          final n = _near[i];
          final urgent = n['status'] == 'FILLING FAST';

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: TapScale(
              onTap: () => _openVenueFromMap(n, 'NEAR YOU'),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  // Slight top-left lift instead of a flat fill — gives the
                  // row some form so four of them don't read as grey bars.
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.09),
                      Colors.white.withOpacity(0.03),
                    ],
                  ),
                  border: Border.all(
                    color: urgent
                        ? AppTheme.gold.withOpacity(0.45)
                        : Colors.white.withOpacity(0.12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 16,
                      spreadRadius: -6,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Poster thumb — bigger, top-anchored so the flyer's
                    // headline survives the square crop.
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AppImage(
                            n['image'],
                            width: 78,
                            height: 88,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                        Positioned(
                          left: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.72),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    color: AppTheme.gold, size: 10),
                                const SizedBox(width: 2),
                                Text(
                                  n['rating']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  n['name']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              Obx(
                                () => TapScale(
                                  onTap: () => _toggleNearSaved(i),
                                  child: AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 240),
                                    transitionBuilder: (child, anim) =>
                                        ScaleTransition(
                                            scale: anim, child: child),
                                    child: Icon(
                                      savedNearby.contains(i)
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      key: ValueKey<bool>(
                                          savedNearby.contains(i)),
                                      color: savedNearby.contains(i)
                                          ? AppTheme.gold
                                          : Colors.white54,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),

                          // Status + remaining tables: the reason to tap.
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: urgent
                                      ? AppTheme.gold.withOpacity(0.18)
                                      : Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: urgent
                                        ? AppTheme.gold.withOpacity(0.6)
                                        : Colors.white.withOpacity(0.16),
                                  ),
                                ),
                                child: Text(
                                  n['status']!,
                                  style: TextStyle(
                                    color: urgent
                                        ? AppTheme.gold
                                        : AppTheme.textSecondary,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  n['slots']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  color: AppTheme.textMuted, size: 12),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  n['sub']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Price + the actual affordance, on one baseline.
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: RichText(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: n['price'],
                                        style: const TextStyle(
                                          color: AppTheme.gold,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: '  onwards',
                                        style: TextStyle(
                                          color: AppTheme.textMuted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: AppTheme.gold.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppTheme.gold.withOpacity(0.5),
                                  ),
                                ),
                                // "View" instead of "Book" — there is no
                                // booking/checkout flow behind this yet;
                                // the whole card already opens the venue's
                                // details on tap, which this label matches.
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'View',
                                      style: TextStyle(
                                        color: AppTheme.gold,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Icon(Icons.arrow_forward_rounded,
                                        color: AppTheme.gold, size: 12),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ).entrance(index: i.clamp(0, 4));
        }),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 8 · Social feed
  // ------------------------------------------------------------------
  Widget _socialFeedSection() {
    if (_posts.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          lead: 'Popular social',
          accent: 'feeds',
          actionLabel: 'See all',
          // Switch to the Social tab (index 3) so the bottom menu stays visible, like the other "See all" links.
          onAction: () => _goToTab(3, const SocialPage()),
        ),
        const SizedBox(height: 14),
        ..._posts.asMap().entries.map((entry) {
          final index = entry.key;
          final post = entry.value;
          final author = post['author'] is Map ? Map<String, dynamic>.from(post['author'] as Map) : <String, dynamic>{};
          final media = (post['mediaList'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          return Padding(
            // Match the 20px inset every other Home section uses; without
            // this the feed cards ran edge-to-edge and looked misaligned.
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
            child: PostWidget(
              key: ValueKey(dstr(post['id'], 'home_post_$index')),
              index: index,
              postId: dstr(post['id']),
              authorId: dstr(author['id']),
              initialLiked: post['likedByMe'] == true,
              initialSaved: post['wishlisted'] == true,
              username: dstr(post['username']),
              userType: dstr(post['userType']),
              userAvatar: dstr(post['userAvatar']),
              captionHighlight: dstr(post['captionHighlight']),
              caption: dstr(post['caption']),
              mediaList: media,
              initialLikes: _n(post['likes']),
              comments: formatSocialCount(_n(post['comments'])),
              views: formatSocialCount(_n(post['views'])),
              timeAgo: dstr(post['timeAgo'], 'Just now'),
              isHomePage: true,
            ).heroEntrance(
              delay: Motion.staggerStep * (index > 2 ? 2 : index),
            ),
          );
        }),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 9 · Join us
  // ------------------------------------------------------------------
  Widget _joinUsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassPanel(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Join Us — Become a Member',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    "Step into India's most exclusive nightlife club",
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TapScale(
                onTap: () => _goToTab(2, const SubscriptionPage()),
                // Ghost treatment on purpose: "Join the Elite Club" in the
                // Club Pass card is the primary gold CTA on this screen, and
                // a second filled gold pill here competes with it.
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppTheme.gold.withOpacity(0.55),
                    ),
                  ),
                  child: const Text(
                    'Get My Card',
                    style: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ).entrance(index: 1),
    );
  }

  // ------------------------------------------------------------------
  // Shared section header
  // ------------------------------------------------------------------
  Widget _sectionHeader({
    required String lead,
    required String accent,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AccentHeading(
        lead: lead,
        accent: accent,
        size: 19,
        trailing: TapScale(
          onTap: onAction,
          child: Row(
            children: [
              Text(
                actionLabel,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const Icon(Icons.keyboard_arrow_right_rounded,
                  color: AppTheme.gold, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Support FAB
  // ------------------------------------------------------------------
  Widget _supportFab() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 70),
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 300),
        offset: _isVisible ? Offset.zero : const Offset(0, 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _isVisible ? 1.0 : 0.0,
          child: TapScale(
            scaleTo: 0.88,
            onTap: () {
              showGeneralDialog(
                context: context,
                barrierColor: Colors.black.withOpacity(0.6),
                barrierDismissible: true,
                barrierLabel: 'Support',
                transitionDuration: const Duration(milliseconds: 400),
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const SupportDialog(),
                transitionBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..rotateX((1 - animation.value) * 0.5)
                      ..scale(animation.value),
                    child: Opacity(opacity: animation.value, child: child),
                  );
                },
              );
            },
            // Support is a tertiary action — a dark disc with a gold rim
            // keeps it findable without out-shouting the real CTAs.
            child: Container(
              width: Get.width / 7,
              height: Get.width / 7,
              decoration: BoxDecoration(
                color: const Color(0xFF16161A),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.gold.withOpacity(0.6)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                // Help / support icon (person with a headset) instead of a bare "?".
                child: Icon(Icons.support_agent_rounded,
                    color: AppTheme.gold, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SupportDialog extends StatelessWidget {
  const SupportDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main Content Card
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2C2C2C),
                  Color(0xFF121212),
                ],
              ),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.8),
                  offset: const Offset(12, 12),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.05),
                  offset: const Offset(-4, -4),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Row (Icon, Texts, Close Button)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Headset Icon Circle
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFCEcece),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Center(
                          child: SvgPicture.asset(
                            "assets/home/help.svg",
                            fit: BoxFit.cover,
                            height: Get.width / 12,
                            width: Get.width / 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Text Column
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Need a help?",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "We're here for you!",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Close Button
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // WhatsApp Gradient Button
                InkWell(
                  onTap: () async {
                    final Uri whatsappUrl = Uri.parse(
                      "https://wa.me/918347337661",
                    );

                    if (await canLaunchUrl(whatsappUrl)) {
                      await launchUrl(
                        whatsappUrl,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      debugPrint("Could not open WhatsApp");
                    }
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [
                          Colors.white,
                          Color(0xFF8B8B8D),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          "assets/home/chat.svg",
                          fit: BoxFit.cover,
                          height: Get.width / 15,
                          width: Get.width / 15,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          "Chat on WhatsApp",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // The Speech Bubble "Tail"
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 40),
            child: CustomPaint(
              size: const Size(20, 15),
              painter: BubbleTailPainter(color: const Color(0xFF121212)),
            ),
          ),
        ],
      ),
    );
  }
}

// CUSTOM PAINTER FOR THE TRIANGLE TAIL
class BubbleTailPainter extends CustomPainter {
  final Color color;

  BubbleTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();

    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width / 2, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
