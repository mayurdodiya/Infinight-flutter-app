import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/VenueScreens/venue_video_viewer.dart';

class GalleryPage extends StatefulWidget {
  final List<Map<String, dynamic>>? mediaList;
  final String? venueName;

  const GalleryPage({
    super.key,
    this.mediaList,
    this.venueName,
  });

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final RxInt selectedFilter = 0.obs; // 0: All, 1: Photos, 2: Videos
  late List<Map<String, dynamic>> galleryItems;

  @override
  void initState() {
    super.initState();
    _initGalleryItems();
  }

  void _initGalleryItems() {
    if (widget.mediaList != null && widget.mediaList!.isNotEmpty) {
      galleryItems = List<Map<String, dynamic>>.from(widget.mediaList!);
    } else {
      galleryItems = [
        {
          "type": "image",
          "url": "assets/gallery/gallery1.jpg",
          "title": "VIP Terrace",
        },
        {
          "type": "video",
          "url": "assets/intro.mp4",
          "thumbnail": "assets/gallery/gallery2.jpg",
          "title": "Club Ambience",
          "duration": "0:30",
        },
        {
          "type": "image",
          "url": "assets/gallery/gallery3.jpg",
          "title": "DJ Booth & Laser",
        },
        {
          "type": "image",
          "url": "assets/gallery/gallery4.jpg",
          "title": "Signature Cocktails",
        },
        {
          "type": "video",
          "url": "assets/intro.mp4",
          "thumbnail": "assets/gallery/gallery5.jpg",
          "title": "Dancefloor Highlights",
          "duration": "0:45",
        },
        {
          "type": "image",
          "url": "assets/gallery/gallery6.jpg",
          "title": "Lounge Seating",
        },
      ];
    }
  }

  List<Map<String, dynamic>> get _filteredItems {
    if (selectedFilter.value == 1) {
      return galleryItems.where((i) => i["type"] == "image").toList();
    } else if (selectedFilter.value == 2) {
      return galleryItems.where((i) => i["type"] == "video").toList();
    }
    return galleryItems;
  }

  void _handleMediaTap(Map<String, dynamic> item) {
    final String title = item["title"] ?? widget.venueName ?? "Venue Media";
    if (item["type"] == "video") {
      VenueFullscreenVideoViewer.open(
        context,
        videoUrl: item["url"] ?? "assets/intro.mp4",
        title: title,
      );
    } else {
      VenueFullscreenImageViewer.open(
        context,
        imageUrl: item["url"] ?? "assets/gallery/gallery1.jpg",
        title: title,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.venueName ?? "Gallery";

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
          leading: Material(
            color: Colors.transparent,
            child: TapScale(
              onTap: () {
                Get.back();
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: Get.width / 9,
                  height: Get.width / 9,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            "$title Gallery",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Chips (All, Photos, Videos)
              Obx(
                () => Row(
                  children: [
                    _filterChip("All Media", 0, Icons.grid_view_rounded),
                    const SizedBox(width: 8),
                    _filterChip("Photos", 1, Icons.photo_camera_rounded),
                    const SizedBox(width: 8),
                    _filterChip("Videos", 2, Icons.videocam_rounded),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Media Grid
              Expanded(
                child: Obx(() {
                  final items = _filteredItems;
                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        "No media available in this category",
                        style: TextStyle(color: Colors.white54),
                      ),
                    );
                  }

                  return GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final bool isVideo = item["type"] == "video";
                      final String imagePath = isVideo
                          ? (item["thumbnail"] ??
                              item["url"] ??
                              "assets/gallery/gallery2.jpg")
                          : (item["url"] ?? "assets/gallery/gallery1.jpg");

                      return TapScale(
                        onTap: () => _handleMediaTap(item),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Image / Thumbnail
                              Image.asset(
                                imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: Colors.white10,
                                  child: const Icon(
                                    Icons.broken_image_rounded,
                                    color: Colors.white30,
                                  ),
                                ),
                              ),

                              // Gradient Vignette
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.70),
                                    ],
                                    stops: const [0.5, 1.0],
                                  ),
                                ),
                              ),

                              // Play Button for Videos
                              if (isVideo)
                                Center(
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.55),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.35),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                        "assets/gallery/play.svg",
                                        width: 20,
                                        height: 20,
                                        colorFilter: const ColorFilter.mode(
                                          Colors.white,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Top Badge (VIDEO / PHOTO)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isVideo
                                        ? const Color(0xffFF3B30)
                                            .withValues(alpha: 0.85)
                                        : Colors.black.withValues(alpha: 0.60),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white
                                          .withValues(alpha: 0.20),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isVideo
                                            ? Icons.videocam_rounded
                                            : Icons.photo_rounded,
                                        color: Colors.white,
                                        size: 11,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        isVideo ? "VIDEO" : "PHOTO",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 8,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Bottom Label
                              if (item["title"] != null)
                                Positioned(
                                  bottom: 10,
                                  left: 10,
                                  right: 10,
                                  child: Text(
                                    item["title"],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ).entrance(index: index % 6);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, int index, IconData icon) {
    final bool active = selectedFilter.value == index;

    return TapScale(
      onTap: () => selectedFilter.value = index,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xffFFC300)
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? const Color(0xffFFC300)
                : Colors.white.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? Colors.black : Colors.white70,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.black : Colors.white70,
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
