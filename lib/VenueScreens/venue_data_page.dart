import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:login/Utils/comment_bottom_sheet.dart';
import 'package:login/Services/api.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/pinch_zoom.dart';
import 'package:login/Utils/club_data.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/VenueScreens/venue_video_viewer.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:login/HomeScreens/explore_page.dart';
import 'package:login/SocialScreens/user_profile_data.dart';
import 'package:login/HomeScreens/social_page.dart';

class VenueDataPage extends StatefulWidget {
  final String? venueName;
  final String? tag;
  final String? location;
  final String? rating;
  final String? price;
  final String? type;
  final String? description;
  final List<String>? images;
  final String? videoUrl;
  final List<Map<String, dynamic>>? mediaList;
  final String? distance;
  final String? timing;
  final bool? isFavorite;
  final ValueChanged<bool>? onFavoriteToggle;

  /// Backend id. When set, fresh detail (media, menu, events, wishlist state)
  /// is fetched from the API; the other fields act as the first-paint fallback.
  final String? venueId;

  const VenueDataPage({
    super.key,
    this.venueName,
    this.tag,
    this.location,
    this.rating,
    this.price,
    this.type,
    this.description,
    this.images,
    this.videoUrl,
    this.mediaList,
    this.distance,
    this.timing,
    this.isFavorite,
    this.onFavoriteToggle,
    this.venueId,
  });

  @override
  State<VenueDataPage> createState() => _VenueDataPageState();
}

class _VenueDataPageState extends State<VenueDataPage> {
  final RxInt currentIndex = 0.obs;
  final RxInt selectedTab = 0.obs;

  late RxList<Map<String, dynamic>> mediaList;
  late RxBool isFav;

  /// Upcoming events at this venue (from the backend), shaped for
  /// [_VenueEventWidget].
  final RxList<Map<String, dynamic>> eventsList = <Map<String, dynamic>>[].obs;

  /// Fresh venue detail from `Api.venue(venueId)`; null until loaded (or when
  /// the page was opened without an id).
  Map<String, dynamic>? _v;
  List<Map<String, dynamic>> _packages = [];
  bool _loadingDetail = false;
  bool _favBusy = false;

  /// Reads [key] from the loaded venue detail, otherwise [fallback].
  String _pick(String key, String? fallback, String def) =>
      dstr(_v?[key], dstr(fallback, def));

  @override
  void initState() {
    super.initState();
    isFav = (widget.isFavorite ?? false).obs;
    _initMediaList();
    _loadDetail();
    _loadPackages();
  }

  Future<void> _loadDetail() async {
    final id = widget.venueId;
    if (id == null || id.isEmpty) return;
    _loadingDetail = true; // first call happens in initState, before build
    try {
      final v = await Api.venue(id);
      if (!mounted) return;
      final items = _mediaFromVenue(v);
      setState(() {
        _v = v;
        _loadingDetail = false;
        isFav.value = v['wishlisted'] == true;
        eventsList.assignAll(dlist(v['events']).map(_eventCard).toList());
        if (items.isNotEmpty) mediaList.assignAll(items);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingDetail = false);
      Get.snackbar('Venue', apiErr(e));
    }
  }

  Future<void> _loadPackages() async {
    try {
      final rows = await Api.offerPackages(venueId: widget.venueId);
      if (!mounted) return;
      setState(() => _packages = rows);
    } catch (_) {
      // Offers tab simply stays empty.
    }
  }

  /// Hero / gallery slides: first photo, the venue video, then remaining photos.
  List<Map<String, dynamic>> _mediaFromVenue(Map<String, dynamic> v) {
    var imgs = dstrings(v['images']);
    final single = dstr(v['image']);
    if (imgs.isEmpty && single.isNotEmpty) imgs = [single];
    final video = dstr(v['video']);
    final items = <Map<String, dynamic>>[];
    if (imgs.isNotEmpty) items.add({"type": "image", "url": imgs[0]});
    if (video.isNotEmpty) {
      items.add({
        "type": "video",
        "url": video,
        "thumbnail": imgs.length > 1 ? imgs[1] : (imgs.isNotEmpty ? imgs[0] : ''),
        "title": "Live Party Vibe",
      });
    }
    for (int i = 1; i < imgs.length; i++) {
      items.add({"type": "image", "url": imgs[i]});
    }
    return items;
  }

  /// Backend event -> the card map [_VenueEventWidget] renders.
  Map<String, dynamic> _eventCard(Map<String, dynamic> e) {
    var media = dlist(e['mediaList']);
    if (media.isEmpty) {
      final img = dstr(e['image']);
      if (img.isNotEmpty) media = [{"type": "image", "url": img}];
    }
    return {
      "id": dstr(e['id']),
      "name": dstr(e['eventName'], dstr(e['name'])),
      "authorName": dstr(e['organizer']),
      "dateTime": dstr(e['dateTimeLabel'], dstr(e['dateLabel'])),
      "location": dstr(e['location']),
      "caption": dstr(e['description']),
      "likes": (e['interestedCount'] as num?)?.toInt() ?? 0,
      "mediaList": media,
    };
  }

  Future<void> _toggleFavorite() async {
    final id = widget.venueId;
    final was = isFav.value;
    isFav.value = !was;
    if (widget.onFavoriteToggle != null) widget.onFavoriteToggle!(isFav.value);
    if (id == null || id.isEmpty || _favBusy) return;
    _favBusy = true;
    try {
      final res = await Api.toggleWishlist('venue', id);
      if (mounted) isFav.value = res['wishlisted'] == true;
    } catch (e) {
      if (mounted) {
        isFav.value = was;
        if (widget.onFavoriteToggle != null) widget.onFavoriteToggle!(was);
        Get.snackbar('Wishlist', apiErr(e));
      }
    } finally {
      _favBusy = false;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _initMediaList() {
    if (widget.mediaList != null && widget.mediaList!.isNotEmpty) {
      mediaList = RxList<Map<String, dynamic>>.from(widget.mediaList!);
    } else {
      final String effectiveVideo = widget.videoUrl ?? "assets/intro.mp4";
      if ((widget.venueId ?? '').isNotEmpty) {
        // A real event/venue from the backend: never pad it with the demo photo set or the
        // fake "Live Party Vibe" video. Show only what the admin uploaded; the detail fetch
        // refreshes this list when it returns.
        final imgs = widget.images ?? const <String>[];
        final real = <Map<String, dynamic>>[];
        if (imgs.isNotEmpty) real.add({"type": "image", "url": imgs[0]});
        final v = widget.videoUrl ?? '';
        if (v.isNotEmpty) {
          real.add({"type": "video", "url": v, "thumbnail": imgs.isNotEmpty ? imgs[0] : '', "title": "Video"});
        }
        for (int i = 1; i < imgs.length; i++) {
          real.add({"type": "image", "url": imgs[i]});
        }
        if (real.isEmpty) real.add({"type": "image", "url": ""});
        mediaList = RxList<Map<String, dynamic>>.from(real);
        return;
      }
      final List<String> defaultImages = [
        "assets/explore/club1.jpg",
        "assets/explore/club2.jpg",
        "assets/explore/club3.jpg",
        "assets/explore/club4.jpg",
        "assets/explore/club5.jpg",
        "assets/explore/club6.jpg",
        "assets/explore/club7.jpg",
        "assets/explore/club8.jpg",
        "assets/explore/club9.jpg",
        "assets/explore/club10.jpg",
      ];
      
      final List<String> rawImages =
          (widget.images != null && widget.images!.isNotEmpty)
              ? widget.images!
              : [...defaultImages, ...defaultImages, ...defaultImages];

      final List<Map<String, dynamic>> items = [];
      // First slide: Hero Photo
      items.add({"type": "image", "url": rawImages[0]});
      // Second slide: Live Video
      items.add({
        "type": "video",
        "url": effectiveVideo,
        "thumbnail": rawImages.length > 1 ? rawImages[1] : rawImages[0],
        "title": "Live Party Vibe",
      });
      // Remaining Photos
      for (int i = 1; i < rawImages.length; i++) {
        // Add dummy videos periodically to break up the images
        if (i % 6 == 0) {
          items.add({
            "type": "video",
            "url": effectiveVideo,
            "thumbnail": rawImages[i],
            "title": "Live DJ Set",
          });
        }
        items.add({"type": "image", "url": rawImages[i]});
      }
      mediaList = RxList<Map<String, dynamic>>.from(items);
    }
  }

  void updateIndex(int index) {
    currentIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final String displayVenueName = _pick('name', widget.venueName, "Juliet");
    final String displayTag = widget.tag ?? "PREMIUM NIGHTLIFE";
    final String displayRating = _pick('rating', widget.rating, "4.8");
    final String displayLocation =
        _pick('location', widget.location, "1 MG Mall, MG Road");
    final String displayType = _pick('tagline', widget.type, "Rooftop Club");
    final String displayPrice = _pick('price', widget.price, "₹3,000 for two");
    final String displayDesc = _pick(
      'description',
      widget.description,
      "Skyline-facing rooftop with a resident house DJ, "
          "a 40-label spirits wall and India's longest infinity bar. "
          "InNight members get priority entry, a reserved deck table "
          "and a complimentary welcome pour.",
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/bg2.jpeg', fit: BoxFit.cover),
          ),

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.20),
                    const Color(0xff08090D).withValues(alpha: 0.90),
                    const Color(0xff08090D),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Hero Carousel with Image and Video support
                Stack(
                  children: [
                    CarouselSlider(
                      options: CarouselOptions(
                        height: Get.width * 1.50,
                        viewportFraction: 1,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 4),
                        autoPlayAnimationDuration: const Duration(
                          milliseconds: 800,
                        ),
                        enlargeCenterPage: false,
                        onPageChanged: (index, reason) {
                          updateIndex(index);
                        },
                      ),
                      items: mediaList.asMap().entries.map((entry) {
                        final int index = entry.key;
                        final Map<String, dynamic> media = entry.value;

                        if (media["type"] == "video") {
                          return _VenueHeroVideoSlide(
                            videoUrl: media["url"],
                            index: index,
                            currentIndex: currentIndex,
                          );
                        }

                        // Image Slide
                        return SizedBox(
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              PinchZoom(
                                child: AppImage(
                                  media["url"] as String?,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.transparent,
                                      const Color(0xff08090D)
                                          .withValues(alpha: 0.95),
                                    ],
                                    stops: const [0.0, 0.45, 1.0],
                                  ),
                                ),
                              ),

                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.35),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                    Positioned(
                      top: 40,
                      left: 18,
                      right: 18,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _glassButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: () {
                              Get.back();
                            },
                          ),
                          Obx(
                            () => _glassButton(
                              icon: isFav.value
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              iconColor: isFav.value
                                  ? const Color(0xffFF3B30)
                                  : Colors.white,
                              onTap: _toggleFavorite,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Venue Hero Title and Info (bottom of hero banner)
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 34,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color:
                                    Colors.white.withValues(alpha: 0.20),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Color(0xffFFC300),
                                  size: 13,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  displayTag.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            displayVenueName.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              decoration: TextDecoration.none,
                            ),
                          ),

                          const SizedBox(height: 9),

                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xffFFC300)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Color(0xffFFC300),
                                      size: 15,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      displayRating,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10),

                              const Icon(
                                Icons.location_on_outlined,
                                color: Color(0xffB3B3B3),
                                size: 14,
                              ),

                              const SizedBox(width: 4),

                              Text(
                                displayLocation,
                                style: const TextStyle(
                                  color: Color(0xffD0D0D0),
                                  fontSize: 11,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Bottom Carousel Indicators (Dots)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Obx(
                        () => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: mediaList.asMap().entries.map((entry) {
                            final bool active =
                                currentIndex.value == entry.key;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: active ? 22 : 6,
                              height: 5,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _infoItem(
                              Icons.nightlife_rounded,
                              displayType,
                            ),
                          ),
                          _verticalDivider(),
                          Expanded(
                            child: _infoItem(
                              Icons.music_note_rounded,
                              _pick('music', null, "Live Music & Video"),
                            ),
                          ),
                        ],
                      ).heroEntrance(delay: Motion.staggerStep * 1),                        const SizedBox(height: 25),

                      const Text(
                        "EXPLORE VENUE",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          decoration: TextDecoration.none,
                        ),
                      ),

                      const SizedBox(height: 14),

                      _buildExploreTabs()
                          .heroEntrance(delay: Motion.staggerStep * 2),

                      const SizedBox(height: 24),

                      Obx(
                        () => _buildTabContent(
                          selectedTab.value,
                          displayVenueName,
                          displayDesc,
                          displayLocation,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
  }) {
    return Material(
      color: Colors.transparent,
      child: TapScale(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.20)),
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: const Color(0xffBFC1C8), size: 16),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xffC4C5CA),
              fontSize: 10,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 18,
      color: Colors.white.withValues(alpha: 0.12),
    );
  }

  Widget _buildExploreTabs() {
    final List<Map<String, dynamic>> tabs = [
      {"title": "Overview", "icon": Icons.info_outline_rounded},
      {"title": "Events", "icon": Icons.calendar_month_outlined},
      {"title": "Menu", "icon": Icons.restaurant_menu_rounded},
      {"title": "Offers", "icon": Icons.local_offer_outlined},
      {"title": "Gallery", "icon": Icons.photo_library_outlined},
    ];

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.asMap().entries.map((entry) {
            final int index = entry.key;
            final item = entry.value;
            final bool isSelected = selectedTab.value == index;

            return Container(
              margin: const EdgeInsets.only(right: 10),
              child: Material(
                color: Colors.transparent,
                child: TapScale(
                  onTap: () {
                    selectedTab.value = index;
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xffFFFFFF),
                                    Color(0xffE2E2E2),
                                  ],
                                )
                              : null,
                          color: isSelected
                              ? null
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.16),
                            width: 1.2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item["icon"] as IconData,
                              color: isSelected
                                  ? Colors.black
                                  : const Color(0xffD0D2D8),
                              size: 17,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              (item["title"] as String).toUpperCase(),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.black
                                    : const Color(0xffD0D2D8),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabContent(
    int index,
    String displayVenueName,
    String displayDesc,
    String displayLocation,
  ) {
    switch (index) {
      case 1:
        return _buildEventsTab();
      case 2:
        return _buildMenuTab();
      case 3:
        return _buildOffersTab();
      case 4:
        return _buildGalleryTab(displayVenueName);
      case 0:
      default:
        return _buildOverviewTab(
          displayDesc,
          displayVenueName,
          displayLocation,
        );
    }
  }

  Widget _buildOverviewTab(
    String displayDesc,
    String displayVenueName,
    String displayLocation,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          "About the venue",
          "A premium nightlife experience in the city.",
        ),
        const SizedBox(height: 13),
        Text(
          displayDesc,
          style: const TextStyle(
            color: Color(0xffA9ABB2),
            fontSize: 12,
            height: 1.7,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: 30),
        _sectionTitle(
          "Why you'll love it",
          "Everything you need for a perfect night.",
        ),
        const SizedBox(height: 15),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
          children: _amenityCards(),
        ),
        const SizedBox(height: 30),
        _sectionTitle(
          "Location",
          "Find us in the heart of Bengaluru.",
        ),
        const SizedBox(height: 15),
        _locationCard(
          displayVenueName,
          displayLocation,
          dstr(_v?['distance'], dstr(widget.distance, "Nearby")),
          _timingLabel(),
        ),
      ],
    );
  }

  String _timingLabel() {
    final t = dstr(_v?['timing']);
    if (t.isNotEmpty) return "Open today • $t";
    return widget.timing ?? "Open today • 7:00 PM - 1:30 AM";
  }

  IconData _amenityIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('roof')) return Icons.roofing_rounded;
    if (n.contains('dj') || n.contains('music') || n.contains('live')) {
      return Icons.music_note_rounded;
    }
    if (n.contains('park') || n.contains('valet')) {
      return Icons.local_parking_rounded;
    }
    if (n.contains('pet')) return Icons.pets_rounded;
    if (n.contains('bar') || n.contains('drink')) return Icons.local_bar_rounded;
    if (n.contains('ac') || n.contains('air')) return Icons.ac_unit_rounded;
    return Icons.check_circle_outline_rounded;
  }

  /// "Why you'll love it" tiles — the venue's amenities when the backend
  /// supplied them, otherwise the original defaults.
  List<Widget> _amenityCards() {
    final amenities = dstrings(_v?['amenities']);
    if (amenities.isNotEmpty) {
      return amenities.map((a) => _featureCard(_amenityIcon(a), a)).toList();
    }
    return [
      _featureCard(Icons.roofing_rounded, "Rooftop seating"),
      _featureCard(Icons.music_note_rounded, "Live DJ & visual lasers"),
      _featureCard(Icons.local_parking_rounded, "Valet parking"),
      _featureCard(Icons.pets_rounded, "Pet friendly"),
    ];
  }

  Widget _emptyNote(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xff8F9198),
            fontSize: 12,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  Widget _buildEventsTab() {
    if (eventsList.isEmpty) {
      return _emptyNote(
        _loadingDetail ? "Loading events…" : "No upcoming events at this venue.",
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: eventsList.length,
          itemBuilder: (context, index) {
            final event = eventsList[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 25.0),
              child: _VenueEventWidget(event: event),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMenuTab() {
    final bool hasId = widget.venueId != null && widget.venueId!.isNotEmpty;
    if (hasId && _v == null) {
      return _loadingDetail
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          : _emptyNote("Menu is unavailable right now.");
    }
    final List<Map<String, dynamic>> menuPages = _v != null
        ? dlist(_v!['menus'])
        : ClubData.menuFor(widget.venueName);

    if (menuPages.isEmpty) return _emptyNote("No menu has been added yet.");

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: menuPages.length,
      separatorBuilder: (context, index) => const SizedBox(height: 18),
      itemBuilder: (context, index) {
        return _buildInPageMenuCard(menuPages[index]);
      },
    );
  }

  Widget _buildInPageMenuCard(Map<String, dynamic> page) {
    return Material(
      color: Colors.transparent,
      child: TapScale(
        onTap: () {
          VenueFullscreenImageViewer.open(
            context,
            imageUrl: page["image"],
            title: page["title"] ?? "Menu",
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 694 / 554,
                  child: AppImage(
                    page["image"] as String?,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1,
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

  Widget _buildOffersTab() {
    final List<Map<String, String>> offerData = _packages
        .map((r) => <String, String>{
              "tabTitle": dstr(r['tabTitle']),
              "cardTitle": dstr(r['cardTitle']),
              "cardSubtitle": dstr(r['cardSubtitle']),
              "image": dstr(r['image']),
            })
        .toList();

    if (offerData.isEmpty) return _emptyNote("No offers available right now.");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: offerData.map((offer) => Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: _buildVenueOfferHeroCard(offer),
      )).toList(),
    );
  }

  Widget _buildVenueOfferHeroCard(Map<String, String> offer) {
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
                  height: 300,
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

  Widget _buildGalleryTab(String displayVenueName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: mediaList.length,
          itemBuilder: (context, index) {
            final media = mediaList[index];
            final bool isVideo = media["type"] == "video";

            return TapScale(
              onTap: () {
                final initialIndex = mediaList.indexOf(media);
                VenueFullscreenImageViewer.open(
                  context,
                  mediaList: mediaList,
                  initialIndex: initialIndex != -1 ? initialIndex : 0,
                  title: "$displayVenueName Gallery",
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(
                      (media["thumbnail"] ?? media["url"]) as String?,
                      fit: BoxFit.cover,
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                  if (isVideo)
                    Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.60),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
      ],
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xff686A72),
            fontSize: 10,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }

  Widget _featureCard(IconData icon, String title) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xffD5D5D8),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationCard(
    String venueName,
    String location,
    String distance,
    String timing,
  ) {
    return TapScale(
      onTap: () async {
        final query = Uri.encodeComponent('$venueName $location');
        final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          Get.snackbar('Error', 'Could not open Google Maps');
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xff75BBEF).withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xff75BBEF),
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          venueName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          location,
                          style: const TextStyle(
                            color: Color(0xff8F9198),
                            fontSize: 10,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff75BBEF).withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      distance,
                      style: const TextStyle(
                        color: Color(0xff75BBEF),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.07),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    color: Color(0xff8F9198),
                    size: 15,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      timing,
                      style: const TextStyle(
                        color: Color(0xffA9AAB0),
                        fontSize: 10,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Color(0xff6D6F76),
                    size: 12,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

/// Helper Slide Widget for Inline Carousel / Section Video Playback
class _VenueHeroVideoSlide extends StatefulWidget {
  final String videoUrl;
  final int index;
  final RxInt currentIndex;

  const _VenueHeroVideoSlide({
    required this.videoUrl,
    required this.index,
    required this.currentIndex,
  });

  @override
  State<_VenueHeroVideoSlide> createState() => _VenueHeroVideoSlideState();
}

class _VenueHeroVideoSlideState extends State<_VenueHeroVideoSlide> {
  late VideoPlayerController _controller;
  bool _isInit = false;
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _initVideo();
    _worker = ever(widget.currentIndex, (current) {
      if (!_isInit) return;
      if (current == widget.index) {
        _controller.play();
      } else {
        _controller.pause();
      }
    });
  }

  void _initVideo() {
    if (widget.videoUrl.startsWith('http')) {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(fixMediaUrl(widget.videoUrl)));
    } else {
      _controller = VideoPlayerController.asset(widget.videoUrl);
    }

    _controller.initialize().then((_) {
      if (!mounted) return;
      _controller.setLooping(true);
      _controller.setVolume(0.0);
      if (widget.currentIndex.value == widget.index) {
        _controller.play();
      } else {
        _controller.pause();
      }
      setState(() {
        _isInit = true;
      });
    }).catchError((_) {
      if (!mounted) return;
      setState(() {
        _isInit = false;
      });
    });
  }

  @override
  void dispose() {
    _worker?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_isInit)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: _controller.value.size.width,
              height: _controller.value.size.height,
              child: VideoPlayer(_controller),
            ),
          )
        else
          const Center(
            child: CircularProgressIndicator(
              color: Color(0xffFFC300),
              strokeWidth: 2,
            ),
          ),

        // Top gradient overlay for text readability
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.40),
                Colors.transparent,
                Colors.transparent,
                const Color(0xff08090D).withValues(alpha: 0.95),
              ],
              stops: const [0.0, 0.25, 0.60, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _VenueEventWidget extends StatefulWidget {
  final Map<String, dynamic> event;

  const _VenueEventWidget({required this.event});

  @override
  State<_VenueEventWidget> createState() => _VenueEventWidgetState();
}

class _VenueEventWidgetState extends State<_VenueEventWidget> {
  int currentIndex = 0;
  bool _interested = false;
  late int _interestedCount;
  bool _countInitialized = false;

  @override
  Widget build(BuildContext context) {
    if (!_countInitialized) {
      _interestedCount = (widget.event["likes"] as num?)?.toInt() ?? 0;
      _countInitialized = true;
    }
    final mediaList = widget.event["mediaList"] as List;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Media Carousel
              SizedBox(
                height: Get.width * 0.7,
                child: Stack(
                  children: [
                    CarouselSlider(
                      options: CarouselOptions(
                        height: Get.width * 0.7,
                        autoPlay: false,
                        viewportFraction: 1.0,
                        enableInfiniteScroll: false,
                        onPageChanged: (index, reason) {
                          setState(() {
                            currentIndex = index;
                          });
                        },
                      ),
                      items: mediaList.asMap().entries.map((entry) {
                        final mediaIndex = entry.key;
                        final media = entry.value;
                        if (media["type"] == "video") {
                          return FeedVideoPlayer(
                            videoUrl: media["url"],
                            autoPlay: currentIndex == mediaIndex,
                            isMuted: true,
                          );
                        } else {
                          return SizedBox(
                            width: double.infinity,
                            child: PinchZoom(child: AppImage(media["url"] as String?, fit: BoxFit.cover)),
                          );
                        }
                      }).toList(),
                    ),
                    if (mediaList.length > 1)
                      Positioned(
                        bottom: 12.0,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: mediaList.asMap().entries.map((entry) {
                            return Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 4.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentIndex == entry.key
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.5),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
              // Event Details
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event["name"],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.business, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.event["authorName"],
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          dstr(widget.event["dateTime"]),
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.event["location"],
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.event["caption"],
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "$_interestedCount Interested",
                          style: const TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _interested = !_interested;
                              _interestedCount += _interested ? 1 : -1;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            decoration: BoxDecoration(
                              gradient: _interested
                                  ? null
                                  : const LinearGradient(
                                      colors: [Color(0xffF9F9F9), Color(0xff7A7B7F)],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                              color: _interested ? Colors.white.withOpacity(0.12) : null,
                              borderRadius: BorderRadius.circular(20),
                              border: _interested
                                  ? Border.all(color: Colors.white.withOpacity(0.35))
                                  : null,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _interested ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                                  color: _interested ? Colors.white : Colors.black87,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _interested ? "Interested" : "I'm Interested",
                                  style: TextStyle(
                                    color: _interested ? Colors.white : Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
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
  }
}


/// Opens [VenueDataPage] from a backend venue object (list item or offer).
/// Passes the id so the page loads fresh detail and wishlist state.
Future<void> openVenuePage(
  Map<String, dynamic> v, {
  String tag = 'PREMIUM VENUE',
}) async {
  var gallery = dstrings(v['images']);
  final single = dstr(v['image']);
  if (gallery.isEmpty && single.isNotEmpty) gallery = [single];
  final timing = dstr(v['timing']);
  await Get.to(
    () => VenueDataPage(
      venueId: dstr(v['id']),
      venueName: dstr(v['name']),
      tag: tag,
      location: dstr(v['location']),
      rating: dstr(v['rating']),
      price: dstr(v['price']),
      type: dstr(v['tagline']),
      description: dstr(v['description']),
      images: gallery.isEmpty ? null : gallery,
      videoUrl: dstr(v['video']).isEmpty ? null : dstr(v['video']),
      distance: dstr(v['distance']).isEmpty ? null : dstr(v['distance']),
      timing: timing.isEmpty ? null : 'Open today • $timing',
      isFavorite: v['wishlisted'] == true,
      onFavoriteToggle: (fav) => v['wishlisted'] = fav,
    ),
    transition: Transition.fadeIn,
  );
}
