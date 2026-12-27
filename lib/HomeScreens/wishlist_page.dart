import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Utils/motion.dart';
import 'events_page.dart';
import 'package:login/VenueScreens/venue_data_page.dart';
import 'event_data_page.dart';
import '../Services/api.dart';
import '../Utils/app_image.dart';
import 'social_page.dart' show PostWidget, formatSocialCount;

/// Loads the wishlist from the backend and shares it with both tabs.
class _WishlistController extends GetxController {
  final events = <Map<String, dynamic>>[].obs;
  final venues = <Map<String, dynamic>>[].obs;
  final posts = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    hasError.value = false;
    try {
      final res = await Api.wishlist();
      final data = res['data'];
      final m = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      List<Map<String, dynamic>> conv(dynamic v) => v is List
          ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : <Map<String, dynamic>>[];
      events.assignAll(conv(m['events']));
      venues.assignAll(conv(m['venues']));
      posts.assignAll(conv(m['posts']));
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggle(String type, String id) async {
    try {
      await Api.toggleWishlist(type, id);
    } catch (_) {}
  }
}

String _str(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  final t = v.toString();
  return t.isEmpty ? fallback : t;
}

List<String> _strList(dynamic v) =>
    v is List ? v.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() : <String>[];

List<Map<String, dynamic>> _mediaList(Map<String, dynamic> m) {
  final ml = m['mediaList'];
  if (ml is List && ml.isNotEmpty) {
    return ml.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  final out = <Map<String, dynamic>>[];
  final video = _str(m['video'] ?? m['videoUrl']);
  if (video.isNotEmpty) out.add({'type': 'video', 'url': video});
  for (final u in _strList(m['images'])) {
    out.add({'type': 'image', 'url': u});
  }
  return out;
}

Widget _stateView(_WishlistController c, String emptyText, Widget Function() list) {
  return Obx(() {
    if (c.isLoading.value) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    if (c.hasError.value) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Unable to load wishlist", style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => c.load(),
              child: const Text("Retry", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
    return list();
  });
}

class WishlistPage extends StatelessWidget {
  WishlistPage({super.key});

  final RxInt tabIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    final _WishlistController wl = Get.put(_WishlistController());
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "WISHLIST",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TapScale(
                    onTap: () {
                      tabIndex.value = 0;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      decoration: tabIndex.value == 0 ? BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xffF9F9F9),
                            Color(0xff7A7B7F),
                          ],
                        ), // Light, slightly opaque background
                        borderRadius: BorderRadius.circular(20),
                      ) : BoxDecoration(
                        color: Colors.white.withOpacity(0.12), // Translucent dark appearance
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2), // Subtle border
                          width: 1,
                        ),
                      ),
                      child: Center(child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8, right: 15, left: 15),
                        child: Text("EVENTS", style: TextStyle(color: tabIndex.value == 0 ? Colors.black : const Color(0xffB3B3B3), fontSize: 12, fontWeight: tabIndex.value == 0 ? FontWeight.bold : null),),
                      )),
                    ),
                  ),
                  const SizedBox(width: 15),
                  TapScale(
                    onTap: () {
                      tabIndex.value = 1;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      decoration: tabIndex.value == 1 ? BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xffF9F9F9),
                            Color(0xff7A7B7F),
                          ],
                        ), // Light, slightly opaque background
                        borderRadius: BorderRadius.circular(20),
                      ) : BoxDecoration(
                        color: Colors.white.withOpacity(0.12), // Translucent dark appearance
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2), // Subtle border
                          width: 1,
                        ),
                      ),
                      child: Center(child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8, right: 15, left: 15),
                        child: Text("VENUE", style: TextStyle(color: tabIndex.value == 1 ? Colors.black : const Color(0xffB3B3B3), fontSize: 12, fontWeight: tabIndex.value == 1 ? FontWeight.bold : null),),
                      )),
                    ),
                  ),
                  const SizedBox(width: 15),
                  TapScale(
                    onTap: () {
                      tabIndex.value = 2;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      decoration: tabIndex.value == 2 ? BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xffF9F9F9),
                            Color(0xff7A7B7F),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ) : BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Center(child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8, right: 15, left: 15),
                        child: Text("POSTS", style: TextStyle(color: tabIndex.value == 2 ? Colors.black : const Color(0xffB3B3B3), fontSize: 12, fontWeight: tabIndex.value == 2 ? FontWeight.bold : null),),
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: Obx(() {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: tabIndex.value == 0
                    ? _EventsTabView(wl)
                    : tabIndex.value == 1
                        ? _VenueTabView(wl)
                        : _PostsTabView(wl),
              );
            }),
          ),
        ],
      ),
    ));
  }
}

class _EventsTabView extends StatelessWidget {
  final _WishlistController c;
  const _EventsTabView(this.c);

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('wl-events'),
      child: _stateView(c, 'No saved events yet', () {
        final items = c.events.toList();
        if (items.isEmpty) {
          return const Center(
            child: Text("No saved events yet", style: TextStyle(color: Color(0xffB3B3B3), fontSize: 16)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final event = items[index];
            final id = _str(event['id'] ?? event['_id']);
            final images = _strList(event['images']);
            final name = _str(event['eventName'] ?? event['name']);
            final timing = _str(event['timingLabel'] ?? event['timing']);
            return GestureDetector(
              onTap: () async {
                // Same opener as Home/Explore: passes the id so the page loads the full event
                // (real media, venue, menu) and toggles the wishlist itself.
                await openEventPage(event);
                c.load(silent: true);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: appImageProvider(images.isNotEmpty ? images[0] : null),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  timing,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// Posts the user bookmarked. Each one is the same card used in the Social feed (like, comment, share, unsave).
class _PostsTabView extends StatelessWidget {
  final _WishlistController c;
  const _PostsTabView(this.c);

  static int _n(dynamic v) => v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('wl-posts'),
      child: _stateView(c, 'No saved posts yet', () {
        final items = c.posts.toList();
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "No saved posts yet.\nTap the bookmark on any post to save it here.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xffB3B3B3), fontSize: 16),
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 40),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final post = items[index];
            final author = post['author'] is Map ? Map<String, dynamic>.from(post['author'] as Map) : <String, dynamic>{};
            final media = (post['mediaList'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: PostWidget(
                key: ValueKey(_str(post['id'], 'saved_$index')),
                index: index,
                postId: _str(post['id']),
                authorId: _str(author['id']),
                initialLiked: post['likedByMe'] == true,
                initialSaved: true,
                // When the user un-bookmarks a card here, refresh so it leaves the list.
                onSaveChanged: () => c.load(silent: true),
                username: _str(post['username']),
                userType: _str(post['userType']),
                userAvatar: _str(post['userAvatar']),
                captionHighlight: _str(post['captionHighlight']),
                caption: _str(post['caption']),
                mediaList: media,
                initialLikes: _n(post['likes']),
                comments: formatSocialCount(_n(post['comments'])),
                views: formatSocialCount(_n(post['views'])),
                timeAgo: _str(post['timeAgo'], 'Just now'),
              ),
            );
          },
        );
      }),
    );
  }
}

class _VenueTabView extends StatelessWidget {
  final _WishlistController c;
  const _VenueTabView(this.c);

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('wl-venues'),
      child: _stateView(c, 'No saved venues yet', () {
        final items = c.venues.toList();
        if (items.isEmpty) {
          return const Center(
            child: Text("No saved venues yet", style: TextStyle(color: Color(0xffB3B3B3), fontSize: 16)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final venue = items[index];
            final id = _str(venue['id'] ?? venue['_id']);
            final images = _strList(venue['images']);
            final name = _str(venue['name'] ?? venue['venueName']);
            final cats = _strList(venue['category']);
            return GestureDetector(
              onTap: () async {
                await openVenuePage(venue);
                c.load(silent: true);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: appImageProvider(images.isNotEmpty ? images[0] : null),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _str(venue['location']),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
