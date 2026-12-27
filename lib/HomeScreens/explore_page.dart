import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/session.dart';
import 'package:login/VenueScreens/venue_data_page.dart';

import '../Utils/app_image.dart';
import '../Utils/user_avatar.dart';
import '../Utils/app_theme.dart';
import '../Utils/club_data.dart';
import '../Utils/motion.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final RxString searchQuery = ''.obs;
  final RxBool searchOpen = false.obs;
  final RxInt deckIndex = 0.obs;

  final TextEditingController _searchController = TextEditingController();
  late final PageController _deck =
      PageController(viewportFraction: 0.82);

  /// Venues served by the backend; filtered client-side by the search box.
  final RxList<Map<String, dynamic>> _venues = <Map<String, dynamic>>[].obs;
  bool _loading = true;
  List<String> _ticker = AppConfigCache.ticker;

  @override
  void initState() {
    super.initState();
    _loadVenues();
    _loadConfig();
  }

  Future<void> _loadVenues() async {
    try {
      final rows = await Api.venues();
      if (!mounted) return;
      _venues.assignAll(rows);
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar('Venues', apiErr(e));
    }
  }

  Future<void> _loadConfig() async {
    await AppConfigCache.load();
    if (!mounted) return;
    setState(() => _ticker = AppConfigCache.ticker);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _deck.dispose();
    super.dispose();
  }

  /// Free-text search applied to the venue deck.
  List<Map<String, dynamic>> get _filtered {
    final q = searchQuery.value.trim().toLowerCase();

    return _venues.where((v) {
      if (q.isEmpty) return true;
      return '${v['name']} ${v['location']} ${v['tagline']} ${v['address']}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

  void _openVenue(Map<String, dynamic> v) => openVenuePage(v);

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
        color: Colors.black.withOpacity(0.5),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            bottom: false,
            // Scrolls rather than using Expanded: on short devices an
            // Expanded deck collapsed the 9:16 posters into a landscape
            // sliver. A fixed, poster-proportional deck keeps the artwork
            // correct and lets the page scroll when headroom is tight.
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),
                  _headline(),
                  _searchField(),
                  const SizedBox(height: 18),
                  LiveTicker(
                    key: ValueKey(_ticker.join('|')),
                    messages: _ticker,
                  ),
                  const SizedBox(height: 4),
                  _deckArea(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Header: avatar · name · action circles
  // ------------------------------------------------------------------
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: GlassPanel(
        radius: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.goldGradient,
              ),
              child: UserAvatar(
                radius: 20,
                src: dstr(Session.user?['avatar']),
                name: dstr(Session.user?['name'], dstr(Session.user?['username'])),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                dstr(Session.user?['name'], 'Guest'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Obx(
              () => _circleButton(
                icon: searchOpen.value
                    ? Icons.close_rounded
                    : Icons.search_rounded,
                onTap: () {
                  searchOpen.value = !searchOpen.value;
                  if (!searchOpen.value) {
                    _searchController.clear();
                    searchQuery.value = '';
                    FocusScope.of(context).unfocus();
                  }
                },
              ),
            ),
          ],
        ),
      ).entrance(index: 0),
    );
  }

  Widget _circleButton({required IconData icon, VoidCallback? onTap}) {
    return TapScale(
      onTap: onTap,
      child: Container(
        width: 44, // minimum comfortable touch target
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.08),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }

  Widget _headline() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Experience beyond\nExpectations',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.9,
            ),
          ).entrance(index: 1),
          const SizedBox(height: 8),
          const Text(
            'Discover premium venues',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ).entrance(index: 2),
        ],
      ),
    );
  }

  /// Slides open from the header search button — keeps the original
  /// free-text filtering, just without permanently occupying the layout.
  Widget _searchField() {
    return Obx(
      () => AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: searchOpen.value
            ? Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: GlassPanel(
                  radius: 26,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded,
                          color: AppTheme.textSecondary, size: 19),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (v) => searchQuery.value = v,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                          cursorColor: AppTheme.gold,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                            hintText: 'Search venues, areas, music…',
                            hintStyle: TextStyle(
                                color: AppTheme.textMuted, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
                .animate()
                .fadeIn(duration: 220.ms)
                .slideY(begin: -0.15, end: 0, curve: Curves.easeOutCubic)
            : const SizedBox(width: double.infinity),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Swipeable poster deck
  // ------------------------------------------------------------------
  Widget _deckArea() {
    // Tie the deck to screen WIDTH so the card keeps a poster-like ratio
    // (~0.69) on every device, instead of being squeezed by leftover height.
    final double deckHeight = Get.width * 1.18;

    return Obx(() {
      final data = _filtered;

      if (_loading && data.isEmpty) {
        return SizedBox(
          height: deckHeight,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      }

      if (data.isEmpty) {
        return SizedBox(height: deckHeight, child: _emptyState());
      }

      return Column(
        children: [
          SizedBox(
            height: deckHeight,
            child: PageView.builder(
              controller: _deck,
              itemCount: data.length,
              onPageChanged: (i) => deckIndex.value = i,
              itemBuilder: (context, i) {
                return AnimatedBuilder(
                  animation: _deck,
                  builder: (context, child) {
                    // Cards behind the active one sit smaller and lower,
                    // producing the stacked-deck look from the reference.
                    double delta = 0;
                    if (_deck.position.hasContentDimensions) {
                      delta = (_deck.page ?? 0) - i;
                    } else {
                      delta = -i.toDouble();
                    }
                    final abs = delta.abs().clamp(0.0, 1.0);
                    return Transform.translate(
                      offset: Offset(0, abs * 26),
                      child: Transform.rotate(
                        angle: delta * -0.045,
                        child: Transform.scale(
                          scale: 1 - (abs * 0.10),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 16, 10, 10),
                    child: _posterCard(data[i], i),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          _deckDots(data.length),
          // Bottom bar = safe-area inset + 12 padding + 70 height, and the
          // host Scaffold uses extendBody, so reserve that plus breathing
          // room or the dots sit underneath the nav.
          SizedBox(height: MediaQuery.of(context).padding.bottom + 100),
        ],
      );
    });
  }

  Widget _posterCard(Map<String, dynamic> v, int index) {
    return TapScale(
      scaleTo: 0.97,
      onTap: () => _openVenue(v),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 34,
              spreadRadius: -8,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Source art is 9:16 with the event title at the top;
              // anchor the crop to the top so the headline survives.
              AppImage(
                dstr(v['image']),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),

              // Legibility scrim
              DecoratedBox(
                decoration: BoxDecoration(gradient: AppTheme.posterScrim()),
              ),

              // Rating chip
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.gold.withOpacity(0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppTheme.gold, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        dstr(v['rating']),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Distance chip
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.22)),
                  ),
                  child: Text(
                    dstr(v['distance'], dstr(v['status'])),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),

              // Title block + CTA
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dstr(v['name']),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dstr(v['tagline']),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 11),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldButton,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.goldCore.withOpacity(0.5),
                            blurRadius: 18,
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                      child: const Text(
                        'EXPLORE',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).heroEntrance(delay: Motion.staggerStep * (index.clamp(0, 3)));
  }

  Widget _deckDots(int count) {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final on = i == deckIndex.value;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 260),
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
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.nightlife_rounded,
              color: Colors.white.withOpacity(0.25), size: 54),
          const SizedBox(height: 14),
          const Text(
            'No venues match that search',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try another keyword',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
        ],
      ).animate().fadeIn(duration: 300.ms).scaleXY(begin: 0.95, end: 1),
    );
  }

}
