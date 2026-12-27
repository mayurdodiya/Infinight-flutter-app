import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/session.dart';
import 'package:login/SocialScreens/new_post_page.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/fit_post_image.dart';
import 'package:login/Utils/user_avatar.dart';
import 'package:login/Utils/pinch_zoom.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../Utils/motion.dart';
import '../Utils/comment_bottom_sheet.dart';
import '../Utils/likes_bottom_sheet.dart';
import 'profile_page.dart';
import '../SocialScreens/user_profile_data.dart';
import '../SocialScreens/user_story_page.dart';

class SocialPage extends StatefulWidget {
  const SocialPage({super.key});

  @override
  State<SocialPage> createState() => _SocialPageState();
}

final List<Map<String, dynamic>> dummyPosts = [
    {
      "username": "bianca.arora",
      "userType": "Gold Member",
      "userAvatar": "assets/social/bianca/p1.jpg",
      "captionHighlight": "Weekend glow",
      "caption": "Best nights are the ones we never planned. ✨",
      "mediaList": [
        {"type": "image", "url": "assets/social/bianca/p2.jpg"},
        {"type": "image", "url": "assets/social/bianca/p3.jpg"},
        {"type": "image", "url": "assets/social/bianca/p4.jpg"},
      ],
      "likes": 12400,
      "comments": "486",
      "views": "8,420",
      "timeAgo": "1 hour ago",
    },
    {
      "username": "bianca.arora",
      "userType": "Gold Member",
      "userAvatar": "assets/social/bianca/p1.jpg",
      "captionHighlight": "After hours",
      "caption": "When the DJ plays your song at 2 AM. 🎧",
      "mediaList": [
        {"type": "video", "url": "assets/social/bianca/v1.mp4"},
      ],
      "likes": 8900,
      "comments": "312",
      "views": "5,110",
      "timeAgo": "6 hours ago",
    },
    {
      "username": "daman.raj",
      "userType": "Platinum Member",
      "userAvatar": "assets/social/daman/p1.jpg",
      "captionHighlight": "Floor was insane",
      "caption": "Nothing but bass and good company tonight. 🔥",
      "mediaList": [
        {"type": "image", "url": "assets/social/daman/p2.jpg"},
        {"type": "image", "url": "assets/social/daman/p3.jpg"},
      ],
      "likes": 15600,
      "comments": "624",
      "views": "11,300",
      "timeAgo": "2 hours ago",
    },
    {
      "username": "daman.raj",
      "userType": "Platinum Member",
      "userAvatar": "assets/social/daman/p1.jpg",
      "captionHighlight": "Back to back sets",
      "caption": "Two venues, one night, zero regrets. 🍸",
      "mediaList": [
        {"type": "video", "url": "assets/social/daman/v1.mp4"},
        {"type": "image", "url": "assets/social/daman/p4.jpg"},
      ],
      "likes": 7300,
      "comments": "245",
      "views": "4,860",
      "timeAgo": "9 hours ago",
    },
    {
      "username": "nehreet.kaur",
      "userType": "Silver Member",
      "userAvatar": "assets/social/nehreet/profile.jpg",
      "captionHighlight": "Main stage energy",
      "caption": "Lost in the lights till sunrise. 🌅",
      "mediaList": [
        {"type": "video", "url": "assets/social/nehreet/v1.mp4"},
      ],
      "likes": 9800,
      "comments": "398",
      "views": "6,740",
      "timeAgo": "3 hours ago",
    },
    {
      "username": "nehreet.kaur",
      "userType": "Silver Member",
      "userAvatar": "assets/social/nehreet/profile.jpg",
      "captionHighlight": "Squad goals",
      "caption": "Same squad, new city, better stories. 💫",
      "mediaList": [
        {"type": "video", "url": "assets/social/nehreet/v2.mp4"},
      ],
      "likes": 6400,
      "comments": "201",
      "views": "3,980",
      "timeAgo": "1 day ago",
    },
    {
      "username": "sahej.garewall",
      "userType": "Titanium Member",
      "userAvatar": "assets/social/sahej/p1.jpg",
      "captionHighlight": "Table booked",
      "caption": "Sparklers, champagne and the whole crew. 🥂",
      "mediaList": [
        {"type": "image", "url": "assets/social/sahej/p2.jpg"},
        {"type": "image", "url": "assets/social/sahej/p3.jpg"},
        {"type": "image", "url": "assets/social/sahej/p4.jpg"},
      ],
      "likes": 21500,
      "comments": "874",
      "views": "15,220",
      "timeAgo": "4 hours ago",
    },
    {
      "username": "sahej.garewall",
      "userType": "Titanium Member",
      "userAvatar": "assets/social/sahej/p1.jpg",
      "captionHighlight": "Golden hour",
      "caption": "Rooftop sundowns hit different. 🌇",
      "mediaList": [
        {"type": "image", "url": "assets/social/sahej/p5.jpg"},
        {"type": "image", "url": "assets/social/sahej/p6.jpg"},
      ],
      "likes": 13200,
      "comments": "512",
      "views": "9,640",
      "timeAgo": "12 hours ago",
    },
    {
      "username": "sparya",
      "userType": "Founding Member",
      "userAvatar": "assets/social/sparya/p1.jpg",
      "captionHighlight": "Neon nights",
      "caption": "Danced like nobody was watching. 💃",
      "mediaList": [
        {"type": "image", "url": "assets/social/sparya/p2.jpg"},
        {"type": "image", "url": "assets/social/sparya/p3.jpg"},
      ],
      "likes": 17800,
      "comments": "663",
      "views": "12,480",
      "timeAgo": "5 hours ago",
    },
    {
      "username": "sparya",
      "userType": "Founding Member",
      "userAvatar": "assets/social/sparya/p1.jpg",
      "captionHighlight": "Closing set",
      "caption": "The last track was worth staying for. 🎶",
      "mediaList": [
        {"type": "video", "url": "assets/social/sparya/v1.mp4"},
      ],
      "likes": 10400,
      "comments": "356",
      "views": "7,150",
      "timeAgo": "1 day ago",
    },
    {
      "username": "aarav.mehta",
      "userType": "Platinum Member",
      "userAvatar": "assets/feed/feed1.jpg",
      "captionHighlight": "Beams and haze",
      "caption": "at Eclipse. No phones after midnight.",
      "mediaList": [
        {"type": "image", "url": "assets/feed/new_feed1.jpg"},
        {"type": "video", "url": "assets/intro.mp4"},
        {"type": "image", "url": "assets/explore/club2.jpg"},
      ],
      "likes": 100000,
      "comments": "2M",
      "views": "1,235",
      "timeAgo": "2 hours ago",
    },
    {
      "username": "isha.kapoor",
      "userType": "Titanium Member",
      "userAvatar": "assets/feed/feed2.jpg",
      "captionHighlight": "Golden lights and good vibes",
      "caption": "Friday nights are made for memories.",
      "mediaList": [
        {"type": "image", "url": "assets/feed/new_feed2.jpg"},
        {"type": "image", "url": "assets/explore/club5.jpg"},
      ],
      "likes": 3000000,
      "comments": "50M",
      "views": "15k",
      "timeAgo": "5 hours ago",
    },
    {
      "username": "vikram.s",
      "userType": "Founding Member",
      "userAvatar": "assets/feed/feed3.jpg",
      "captionHighlight": "Lost in the music",
      "caption": "Lights down, volume up.",
      "mediaList": [
        {"type": "video", "url": "assets/feed/vidio1.mp4"},
        {"type": "image", "url": "assets/explore/club2.jpg"},
        {"type": "image", "url": "assets/explore/club4.jpg"},
      ],
      "likes": 100000,
      "comments": "2M",
      "views": "1,235",
      "timeAgo": "1 day ago",
    },
    {
      "username": "maya.singh",
      "userType": "Gold Member",
      "userAvatar": "assets/feed/feed1.jpg",
      "captionHighlight": "Weekend energy",
      "caption": "Ready for an unforgettable night! ✨",
      "mediaList": [
        {"type": "image", "url": "assets/explore/club6.jpg"},
      ],
      "likes": 45000,
      "comments": "12k",
      "views": "300",
      "timeAgo": "2 days ago",
    },
    {
      "username": "rohan.dj",
      "userType": "Platinum Member",
      "userAvatar": "assets/feed/feed2.jpg",
      "captionHighlight": "Vibe check",
      "caption": "Nothing beats a good crowd and loud music. 🎵",
      "mediaList": [
        {"type": "video", "url": "assets/intro.mp4"},
        {"type": "video", "url": "assets/feed/vidio1.mp4"},
      ],
      "likes": 88000,
      "comments": "5.2k",
      "views": "1100",
      "timeAgo": "3 days ago",
    },
    {
      "username": "simran.k",
      "userType": "Silver Member",
      "userAvatar": "assets/feed/feed3.jpg",
      "captionHighlight": "Chilling vibes",
      "caption": "Perfect evening with great friends. 🍹",
      "mediaList": [
        {"type": "image", "url": "assets/explore/club8.jpg"},
        {"type": "video", "url": "assets/feed/vidio1.mp4"},
        {"type": "image", "url": "assets/explore/club10.jpg"},
      ],
      "likes": 22000,
      "comments": "1.5k",
      "views": "150",
      "timeAgo": "1 week ago",
    },
    {
      "username": "karan_beats",
      "userType": "Founding Member",
      "userAvatar": "assets/feed/feed1.jpg",
      "captionHighlight": "Epic drop",
      "caption": "When the bass drops just right. 🎛️",
      "mediaList": [
        {"type": "video", "url": "assets/intro.mp4"},
      ],
      "likes": 125000,
      "comments": "8k",
      "views": "2500",
      "timeAgo": "2 weeks ago",
    },
  ];

/// Same k / M style the post cards have always used.
String formatSocialCount(int count) {
  if (count >= 1000000) {
    return '${(count / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
  } else if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1).replaceAll('.0', '')}k';
  }
  return count.toString();
}

int _asInt(dynamic v) => v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

class _SocialPageState extends State<SocialPage> {
  static const int _pageSize = 10;

  List<Map<String, dynamic>> _posts = [];
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredPosts = [];
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _filterPosts(_searchController.text);
    });
    _scrollController.addListener(() {
      if (_scrollController.hasClients &&
          _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 600) {
        _loadMore();
      }
      if (_scrollController.offset > 200) {
        if (!_showScrollToTop) {
          setState(() {
            _showScrollToTop = true;
          });
        }
      } else {
        if (_showScrollToTop) {
          setState(() {
            _showScrollToTop = false;
          });
        }
      }
    });
    _loadFeed(refresh: true);
  }

  Future<void> _loadFeed({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _loading = _posts.isEmpty;
        _page = 1;
        _hasMore = true;
      });
    }
    try {
      final res = await Api.feed(page: 1, limit: _pageSize);
      if (!mounted) return;
      final rows = (res['data'] as List? ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final total = res['total'];
      setState(() {
        _posts = rows;
        _loading = false;
        _page = 1;
        _hasMore = total is num ? rows.length < total.toInt() : rows.length >= _pageSize;
      });
      _filterPosts(_searchController.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      showApiError(e, 'Could not load feed');
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    setState(() {
      _loadingMore = true;
    });
    try {
      final next = _page + 1;
      final res = await Api.feed(page: next, limit: _pageSize);
      if (!mounted) return;
      final rows = (res['data'] as List? ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final known = _posts.map((p) => p['id']?.toString()).toSet();
      final fresh = rows.where((p) => !known.contains(p['id']?.toString())).toList();
      final total = res['total'];
      setState(() {
        _posts = [..._posts, ...fresh];
        _page = next;
        _loadingMore = false;
        _hasMore = rows.isNotEmpty && (total is num ? _posts.length < total.toInt() : rows.length >= _pageSize);
      });
      _filterPosts(_searchController.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
      });
      showApiError(e, 'Could not load more posts');
    }
  }

  void _filterPosts(String query) {
    final visiblePosts = _posts;
    if (query.isEmpty) {
      setState(() {
        _filteredPosts = visiblePosts;
      });
    } else {
      setState(() {
        _filteredPosts = visiblePosts.where((post) {
          final username = post["username"]?.toString().toLowerCase() ?? '';
          final caption = post["caption"]?.toString().toLowerCase() ?? '';
          final searchLower = query.toLowerCase();
          return username.contains(searchLower) || caption.contains(searchLower);
        }).toList();
      });
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _openStory(Map<String, dynamic> post) async {
    final author = post["author"] is Map ? Map<String, dynamic>.from(post["author"] as Map) : <String, dynamic>{};
    final model = await fetchUserProfileModel(
      userId: author["id"]?.toString(),
      username: post["username"]?.toString(),
    );
    if (model == null || !mounted) return;
    Get.to(
      () => UserStoryPage(authorProfile: model),
      transition: Transition.zoom,
    );
  }

  Widget _buildStoryView() {
    final myAvatar = (Session.user?['avatar'] ?? Session.user?['userAvatar'] ?? '').toString();
    final storiesByUser = <String, Map<String, dynamic>>{};
    for (final post in _posts) {
      final username = post["username"]?.toString();
      if (username != null && username.isNotEmpty) {
        storiesByUser.putIfAbsent(username, () => post);
      }
    }
    final storyPosts = storiesByUser.values.toList();

    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: storyPosts.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 65,
                        height: 65,
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                        ),
                        child: UserAvatar(
                          size: 61,
                          src: myAvatar,
                          name: (Session.user?['name'] ?? Session.user?['username'] ?? '').toString(),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFF0095F6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text("Your Story", style: TextStyle(color: Colors.white, fontSize: 11)),
                ],
              ),
            );
          }

          final post = storyPosts[index - 1];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TapScale(
              onTap: () => _openStory(post),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFf9ce34),
                          Color(0xFFee2a7b),
                          Color(0xFF6228d7),
                        ],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                    ),
                    child: Container(
                      width: 60,
                      height: 60,
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                      ),
                      child: UserAvatar(
                        size: 56,
                        src: post["userAvatar"]?.toString(),
                        name: post["username"]?.toString(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 70,
                    child: Text(
                      post["username"]?.toString() ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg2.jpeg'),
          fit: BoxFit.cover,
          opacity: 0.9,
        ),
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.transparent,
        floatingActionButton: _showScrollToTop
            ? TapScale(
                onTap: _scrollToTop,
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: const Icon(Icons.arrow_upward, color: Colors.white),
                    ),
                  ),
                ),
              )
            : null,
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              floating: true,
              title: const Text("Popular social feeds",style: TextStyle(fontSize: 16,color: Colors.white,fontWeight: FontWeight.bold),),
              actions: [
                TapScale(
                  onTap: () async {
                    await Get.to(const NewPostPage(),transition: Transition.fadeIn);
                    if (mounted) _loadFeed(refresh: true);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.25),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white24,
                        ),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                )
              ],
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(Get.width / 9 + 16.0),
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                  child: Container(
                    width: double.infinity,
                    height: Get.width/9,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12), // Translucent dark appearance
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2), // Subtle border
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10,right: 10),
                            child: Row(
                              children: [
                                Expanded(
                                    flex: 4,
                                    child: TextField(
                                      textAlignVertical: TextAlignVertical.center,
                                      controller: _searchController,
                                      cursorColor: Colors.white,
                                      style: const TextStyle(color: Colors.white,fontSize: 12),
                                      decoration: InputDecoration(
                                          border: InputBorder.none,
                                          hintText: "Search posts...",
                                          hintStyle: const TextStyle(color: Color(0xffB3B3B3),fontSize: 12),
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(horizontal: Get.width/30)
                                      ),
                                    )),
                                const Expanded(
                                    flex: 2,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Icon(Icons.search,color: Colors.white,size: 20,),
                                    ))
                              ],
                            ),
                          )
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _buildStoryView(),
            ),
            if (_loading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
              )
            else if (_filteredPosts.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Text(
                      _searchController.text.isEmpty ? "No posts yet" : "No posts found",
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(top: 8.0, left: 8.0, right: 8.0, bottom: 100.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= _filteredPosts.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator(color: Colors.white)),
                        );
                      }
                      final post = _filteredPosts[index];
                      final author = post["author"] is Map ? Map<String, dynamic>.from(post["author"] as Map) : <String, dynamic>{};
                      final media = (post["mediaList"] as List? ?? const [])
                          .map((e) => Map<String, dynamic>.from(e as Map))
                          .toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 25.0),
                        child: PostWidget(
                          key: ValueKey(post["id"]?.toString() ?? 'post_$index'),
                          index: index,
                          postId: post["id"]?.toString(),
                          authorId: author["id"]?.toString(),
                          initialLiked: post["likedByMe"] == true,
                          username: post["username"]?.toString() ?? '',
                          userType: post["userType"]?.toString() ?? '',
                          userAvatar: post["userAvatar"]?.toString() ?? '',
                          captionHighlight: post["captionHighlight"]?.toString() ?? '',
                          caption: post["caption"]?.toString() ?? '',
                          mediaList: media,
                          initialLikes: _asInt(post["likes"]),
                          comments: formatSocialCount(_asInt(post["comments"])),
                          views: formatSocialCount(_asInt(post["views"])),
                          timeAgo: post["timeAgo"]?.toString() ?? "Just now",
                        ).heroEntrance(delay: Motion.staggerStep * (index > 2 ? 2 : index)),
                      );
                    },
                    childCount: _filteredPosts.length + (_loadingMore ? 1 : 0),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PostWidget extends StatefulWidget {
  final int index;
  final String username;
  final String userType;
  final String userAvatar;
  final String captionHighlight;
  final String caption;
  final List<Map<String, dynamic>> mediaList;
  final int initialLikes;
  final String comments;
  final String views;
  final String timeAgo;
  final bool isHomePage;

  /// Backend ids. When [postId] is null the card behaves as a static (local-only) post.
  final String? postId;
  final String? authorId;
  final bool initialLiked;

  const PostWidget({
    Key? key,
    this.postId,
    this.authorId,
    this.initialLiked = false,
    required this.index,
    required this.username,
    required this.userType,
    required this.userAvatar,
    required this.captionHighlight,
    required this.caption,
    required this.mediaList,
    required this.initialLikes,
    required this.comments,
    required this.views,
    required this.timeAgo,
    this.isHomePage = false,
  }) : super(key: key);

  @override
  _PostWidgetState createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  int currentIndex = 0;
  bool isLiked = false;
  bool isSaved = false;
  bool isMuted = true;
  late int likesCount;
  late String commentsLabel;
  bool _likeBusy = false;

  bool get _live => widget.postId != null && widget.postId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    likesCount = widget.initialLikes;
    isLiked = widget.initialLiked;
    commentsLabel = widget.comments;
  }

  void _openAuthorProfile() {
    if (_live) {
      openUserProfile(userId: widget.authorId, username: widget.username);
    } else {
      Get.to(
        () => ProfilePage(
          userProfile: getUserProfile(widget.username),
          isCurrentUser: false,
          showBackButton: true,
        ),
        transition: Transition.rightToLeftWithFade,
      );
    }
  }

  Future<void> _openAuthorStory() async {
    if (_live) {
      final model = await fetchUserProfileModel(userId: widget.authorId, username: widget.username);
      if (model == null || !mounted) return;
      Get.to(
        () => UserStoryPage(authorProfile: model),
        transition: Transition.zoom,
      );
    } else {
      Get.to(
        () => UserStoryPage(
          authorProfile: getUserProfile(widget.username),
        ),
        transition: Transition.zoom,
      );
    }
  }

  void toggleSave() {
    setState(() {
      isSaved = !isSaved;
    });
  }

  Future<void> toggleLike() async {
    if (_likeBusy) return;
    final previousLiked = isLiked;
    final previousCount = likesCount;
    setState(() {
      if (isLiked) {
        likesCount--;
        isLiked = false;
      } else {
        likesCount++;
        isLiked = true;
      }
    });
    if (!_live) return;
    _likeBusy = true;
    try {
      final res = await Api.toggleLike(widget.postId!);
      _likeBusy = false;
      if (!mounted) return;
      setState(() {
        if (res['liked'] is bool) isLiked = res['liked'] as bool;
        if (res['likesCount'] is num) likesCount = (res['likesCount'] as num).toInt();
      });
    } catch (e) {
      _likeBusy = false;
      if (!mounted) return;
      setState(() {
        isLiked = previousLiked;
        likesCount = previousCount;
      });
      showApiError(e);
    }
  }

  String formatLikes(int likes) {
    if (likes >= 1000000) {
      return '${(likes / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (likes >= 1000) {
      return '${(likes / 1000).toStringAsFixed(1).replaceAll('.0', '')}k';
    }
    return likes.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.2), // Subtle border
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              TapScale(
                                onTap: _openAuthorStory,
                                child: Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFf9ce34),
                                        Color(0xFFee2a7b),
                                        Color(0xFF6228d7),
                                      ],
                                      begin: Alignment.topRight,
                                      end: Alignment.bottomLeft,
                                    ),
                                  ),
                                  child: Container(
                                    height: Get.width/8,
                                    width: Get.width/8,
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.black,
                                    ),
                                    child: UserAvatar(
                                      size: Get.width/8 - 4,
                                      src: widget.userAvatar,
                                      name: widget.username,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TapScale(
                                  onTap: _openAuthorProfile,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(widget.username, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.verified, color: Color(0xFF0095F6), size: 14),
                                        ],
                                      ),
                                      Text(widget.userType, style: const TextStyle(fontSize: 12, color: Color(0xffAFB1B2)))
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Container(
              decoration: const BoxDecoration(
                color: Colors.transparent,
              ),
              child: Stack(
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: Get.width * 0.9,
                      autoPlay: false,
                        viewportFraction: 1.0,
                        enableInfiniteScroll: false,
                        onPageChanged: (index, reason) {
                          setState(() {
                            currentIndex = index;
                          });
                        },
                      ),
                      items: widget.mediaList.asMap().entries.map((entry) {
                        final mediaIndex = entry.key;
                        final media = entry.value;
                        if (media["type"] == "video") {
                          return FeedVideoPlayer(
                            key: ValueKey(media["url"]),
                            videoUrl: media["url"],
                            autoPlay: currentIndex == mediaIndex,
                            isMuted: isMuted,
                          );
                        } else {
                          return SizedBox(
                            width: double.infinity,
                            child: PinchZoom(child: FitPostImage(media["url"]?.toString())),
                          );
                        }
                      }).toList(),
                    ),
                    if (widget.mediaList.length > 1)
                      Positioned(
                        bottom: 12.0,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: widget.mediaList.asMap().entries.map((entry) {
                            return Container(
                              width: Get.width/60,
                              height: Get.width/60,
                              margin: const EdgeInsets.symmetric(horizontal: 4.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentIndex == entry.key
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 2,
                                    spreadRadius: 1,
                                  )
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20))
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: toggleLike,
                                    child: Icon(
                                      isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                                      color: isLiked ? Colors.red : Colors.white, 
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (context) => LikesBottomSheet(
                                          likesCount: likesCount,
                                          postOwnerUsername: widget.username,
                                          postId: _live ? widget.postId : null,
                                        ),
                                      );
                                    },
                                    child: Text(
                                      formatLikes(likesCount),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 15),
                              GestureDetector(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => CommentBottomSheet(
                                      postOwnerUsername: widget.username,
                                      commentsCount: commentsLabel,
                                      postId: _live ? widget.postId : null,
                                      onCountChanged: (n) {
                                        if (mounted) {
                                          setState(() {
                                            commentsLabel = formatSocialCount(n);
                                          });
                                        }
                                      },
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                     SvgPicture.asset("assets/feed/comment.svg",height: Get.width/22,width: Get.width/22,fit: BoxFit.contain,),
                                    const SizedBox(width: 6),
                                    Text(
                                      commentsLabel,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 15),
                              GestureDetector(
                                onTap: () {
                                  Share.share("Check out this awesome post by ${widget.username} on LoginApp! https://loginapp.com");
                                },
                                child: SvgPicture.asset("assets/feed/share.svg",height: Get.width/22,width: Get.width/22,fit: BoxFit.contain,),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: toggleSave,
                                child: Icon(
                                  isSaved ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark, 
                                  color: Colors.white, 
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Get.width/50),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: widget.captionHighlight,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                                const TextSpan(text: " "),
                                TextSpan(
                                  text: widget.caption,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.timeAgo,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FeedVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool isMuted;
  const FeedVideoPlayer({
    super.key,
    required this.videoUrl,
    this.autoPlay = true,
    this.isMuted = false,
  });

  @override
  State<FeedVideoPlayer> createState() => _FeedVideoPlayerState();
}

class _FeedVideoPlayerState extends State<FeedVideoPlayer> {
  VideoPlayerController? _controller;
  final RxBool _hasError = false.obs;
  final RxString _errorMsg = "".obs;
  final RxBool _isInitialized = false.obs;
  final RxBool _isPlaying = false.obs;
  bool _isInitializing = false;

  void _videoListener() {
    if (!mounted || _controller == null) return;
    if (_controller!.value.isInitialized) {
      if (_controller!.value.position >= _controller!.value.duration && _controller!.value.duration != Duration.zero) {
        _controller!.seekTo(Duration.zero);
        if (widget.autoPlay) {
          _controller!.play();
        }
      }
    }
  }

  Future<void> _initializeVideo() async {
    if (_isInitializing || _isInitialized.value) return;
    _isInitializing = true;

    final controller = widget.videoUrl.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(fixMediaUrl(widget.videoUrl)))
        : VideoPlayerController.asset(widget.videoUrl);
    _controller = controller..addListener(_videoListener);

    try {
      await controller.initialize();
      if (!mounted) return;
      if (controller.value.hasError) {
        _hasError.value = true;
        _errorMsg.value = controller.value.errorDescription ?? "Unknown error";
        return;
      }

      await controller.setLooping(true);
      await controller.setVolume(widget.isMuted ? 0 : 1.0);
      if (widget.autoPlay || _isPlaying.value) {
        await controller.play();
        _isPlaying.value = true;
      }
      _isInitialized.value = true;
    } catch (e) {
      if (mounted) {
        _hasError.value = true;
        _errorMsg.value = e.toString();
      }
    } finally {
      _isInitializing = false;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      _initializeVideo();
    }
  }

  @override
  void didUpdateWidget(covariant FeedVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isInitialized.value && _controller != null) {
      if (widget.isMuted != oldWidget.isMuted) {
        _controller!.setVolume(widget.isMuted ? 0 : 1.0);
      }
      if (widget.autoPlay != oldWidget.autoPlay) {
        if (widget.autoPlay && !_controller!.value.isPlaying) {
          _controller!.play();
          _isPlaying.value = true;
        } else if (!widget.autoPlay && _controller!.value.isPlaying) {
          _controller!.pause();
          _isPlaying.value = false;
        }
      }
    } else if (widget.autoPlay && !_isInitialized.value) {
      _initializeVideo();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_hasError.value) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Video Error: ${_errorMsg.value}",
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      
      return Stack(
        fit: StackFit.expand,
        children: [
          if (_isInitialized.value && _controller != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            )
          else
            Container(color: Colors.black87),
            
          if (!_isInitialized.value && _isPlaying.value)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        ],
      );
    });
  }
}
