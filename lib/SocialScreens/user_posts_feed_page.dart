import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/profile_page.dart';
import 'package:login/Services/api.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/SocialScreens/user_profile_data.dart';
import 'package:login/SocialScreens/user_story_page.dart';
import 'package:login/Utils/comment_bottom_sheet.dart';
import 'package:login/Utils/likes_bottom_sheet.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/fit_post_image.dart';
import 'package:login/Utils/user_avatar.dart';
import 'package:login/Utils/pinch_zoom.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/Utils/feed_audio.dart';
import 'package:share_plus/share_plus.dart';

class UserPostsFeedPage extends StatefulWidget {
  final UserProfileModel authorProfile;
  final int initialIndex;

  const UserPostsFeedPage({
    super.key,
    required this.authorProfile,
    this.initialIndex = 0,
  });

  @override
  State<UserPostsFeedPage> createState() => _UserPostsFeedPageState();
}

class _UserPostsFeedPageState extends State<UserPostsFeedPage> {
  late final ScrollController _scrollController;
  late final List<GlobalKey> _itemKeys;

  /// postId -> {likedByMe, likes, comments} fetched from the backend.
  Map<String, Map<String, dynamic>> _live = {};

  /// Posts the user deleted from this screen (hidden right away).
  final Set<String> _removed = {};

  Future<void> _loadLiveState() async {
    try {
      final userId = await resolveUserId(widget.authorProfile.username);
      if (userId == null || !mounted) return;
      final res = await Api.userPosts(userId, limit: 100);
      if (!mounted) return;
      final map = <String, Map<String, dynamic>>{};
      for (final e in (res['data'] as List? ?? const [])) {
        final m = Map<String, dynamic>.from(e as Map);
        map[(m['id'] ?? '').toString()] = m;
      }
      setState(() {
        _live = map;
      });
    } catch (_) {
      // Like state is a nicety; the grid payload already has counts.
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLiveState();
    _scrollController = ScrollController();
    _itemKeys = List.generate(
      widget.authorProfile.posts.length,
      (index) => GlobalKey(),
    );

    // Scroll to the selected post after frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToInitialIndex();
    });
  }

  void _scrollToInitialIndex() {
    if (widget.initialIndex > 0 && widget.initialIndex < widget.authorProfile.posts.length) {
      final targetContext = _itemKeys[widget.initialIndex].currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
          alignment: 0.0,
        );
      } else {
        final screenWidth = MediaQuery.of(context).size.width;
        final estimatedCardHeight = screenWidth + 220.0;
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(
            (widget.initialIndex * estimatedCardHeight).clamp(
              0.0,
              _scrollController.position.maxScrollExtent,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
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
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.4),
          elevation: 0,
          leading: TapScale(
            onTap: () => Navigator.of(context).pop(),
            child: const Center(
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "POSTS",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withOpacity(0.6),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.authorProfile.username,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.verified,
                    color: Color(0xFF0095F6),
                    size: 14,
                  ),
                ],
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14.0),
              child: UserAvatar(
                radius: 17,
                src: widget.authorProfile.userAvatar,
                name: widget.authorProfile.fullName.isNotEmpty ? widget.authorProfile.fullName : widget.authorProfile.username,
              ),
            ),
          ],
        ),
        body: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: widget.authorProfile.posts.length,
          itemBuilder: (context, index) {
            final post = widget.authorProfile.posts[index];
            if (_removed.contains(post.id)) return const SizedBox.shrink();
            return SinglePostFeedCard(
              key: _itemKeys[index],
              onDeleted: () {
                setState(() => _removed.add(post.id));
                // Nothing left to show: go back to the profile.
                if (_removed.length >= widget.authorProfile.posts.length) Navigator.of(context).pop(true);
              },
              post: post,
              authorProfile: widget.authorProfile,
              postIndex: index,
              totalPosts: widget.authorProfile.posts.length,
              live: _live[post.id],
            );
          },
        ),
      ),
    );
  }
}

class SinglePostFeedCard extends StatefulWidget {
  final PostGridItem post;
  final UserProfileModel authorProfile;
  final int postIndex;
  final int totalPosts;

  /// Latest backend state for this post (likedByMe / likes / comments), when known.
  final Map<String, dynamic>? live;

  /// Fired after the owner deletes this post.
  final VoidCallback? onDeleted;

  const SinglePostFeedCard({
    super.key,
    this.live,
    this.onDeleted,
    required this.post,
    required this.authorProfile,
    required this.postIndex,
    required this.totalPosts,
  });

  @override
  State<SinglePostFeedCard> createState() => _SinglePostFeedCardState();
}

class _SinglePostFeedCardState extends State<SinglePostFeedCard> {
  int _currentCarouselIndex = 0;
  bool _isLiked = false;
  bool _isSaved = false;
  bool _saveSyncing = false;
  bool _confirmedSaved = false;
  String? _captionEdited; // set after the owner edits the caption
  bool _isMuted = true;
  bool _showHeartAnimation = false;
  late int _likesCount;
  late String _commentsLabel;

  // Like syncing: the UI flips instantly; one loop sends the user's LATEST choice to the server.
  bool _likeSyncing = false;
  bool _confirmedLiked = false;
  int _confirmedCount = 0;

  static final RegExp _objectId = RegExp(r'^[a-f0-9]{24}$');
  bool get _isLive => _objectId.hasMatch(widget.post.id);

  @override
  void initState() {
    super.initState();
    _likesCount = widget.post.likes;
    _commentsLabel = widget.post.comments;
    _isLiked = widget.post.likedByMe;
    _applyLive(widget.live);
    _confirmedLiked = _isLiked;
    _confirmedCount = _likesCount;
    _confirmedSaved = _isSaved;
  }

  @override
  void didUpdateWidget(covariant SinglePostFeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.live, widget.live) && !_likeSyncing) {
      _applyLive(widget.live);
      _confirmedLiked = _isLiked;
      _confirmedCount = _likesCount;
      _confirmedSaved = _isSaved;
    }
  }

  void _applyLive(Map<String, dynamic>? live) {
    if (live == null) return;
    if (live['likedByMe'] is bool) _isLiked = live['likedByMe'] as bool;
    if (live['wishlisted'] is bool && !_saveSyncing) _isSaved = live['wishlisted'] as bool;
    final likes = live['likes'];
    if (likes is num) _likesCount = likes.toInt();
    final comments = live['comments'];
    if (comments is num) _commentsLabel = _formatLikes(comments.toInt());
  }

  /// Sends the state the user wants (not a blind toggle). If they tap again while a request is
  /// in flight, the loop notices the UI differs from what the server confirmed and sends again.
  Future<void> _syncLike() async {
    if (!_isLive || _likeSyncing) return;
    _likeSyncing = true;
    try {
      for (var i = 0; i < 6 && mounted; i++) {
        final want = _isLiked;
        final res = await Api.toggleLike(widget.post.id, like: want);
        final serverLiked = res['liked'] is bool ? res['liked'] as bool : want;
        final serverCount = res['likesCount'] is num ? (res['likesCount'] as num).toInt() : null;
        _confirmedLiked = serverLiked;
        if (serverCount != null) _confirmedCount = serverCount;
        if (!mounted) return;
        if (_isLiked == serverLiked) {
          setState(() {
            if (serverCount != null) _likesCount = serverCount;
          });
          break;
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLiked = _confirmedLiked;
          _likesCount = _confirmedCount;
        });
        showApiError(e);
      }
    } finally {
      _likeSyncing = false;
    }
  }

  /// Bookmark: flips instantly and saves the user's latest choice on the server (only for real posts).
  Future<void> _toggleSave() async {
    setState(() => _isSaved = !_isSaved);
    if (!_isLive || _saveSyncing) return;
    _saveSyncing = true;
    try {
      for (var i = 0; i < 6 && mounted; i++) {
        final want = _isSaved;
        final res = await Api.toggleWishlist('post', widget.post.id, saved: want);
        final server = res['wishlisted'] is bool ? res['wishlisted'] as bool : want;
        _confirmedSaved = server;
        if (!mounted) return;
        if (_isSaved == server) break;
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaved = _confirmedSaved);
        showApiError(e);
      }
    } finally {
      _saveSyncing = false;
    }
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      if (_isLiked) {
        _likesCount++;
      } else {
        _likesCount = _likesCount > 0 ? _likesCount - 1 : 0;
      }
    });
    _syncLike();
  }

  void _openComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentBottomSheet(
        postOwnerUsername: widget.authorProfile.username,
        postId: _isLive ? widget.post.id : null,
        onCountChanged: (n) {
          if (mounted) {
            setState(() {
              _commentsLabel = _formatLikes(n);
            });
          }
        },
      ),
    );
  }

  void _triggerDoubleTapLike() {
    if (!_isLiked) {
      setState(() {
        _isLiked = true;
        _likesCount++;
        _showHeartAnimation = true;
      });
      _syncLike();
    } else {
      setState(() {
        _showHeartAnimation = true;
      });
    }

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          _showHeartAnimation = false;
        });
      }
    });
  }

  String _formatLikes(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll('.0', '')}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    final mediaWidth = MediaQuery.of(context).size.width;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 0.8,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Author Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                child: Row(
                  children: [
                    // Story Ring Avatar (Tap to open story)
                    TapScale(
                      onTap: () {
                        Get.to(
                          () => UserStoryPage(authorProfile: widget.authorProfile),
                          transition: Transition.fadeIn,
                          duration: const Duration(milliseconds: 250),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFBE9D4F), Color(0xFFD91A46), Color(0xFFA60F93)],
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                          ),
                        ),
                        child: UserAvatar(
                          radius: 17,
                          src: widget.authorProfile.userAvatar,
                          name: widget.authorProfile.fullName.isNotEmpty ? widget.authorProfile.fullName : widget.authorProfile.username,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.authorProfile.username,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.verified, color: Color(0xFF0095F6), size: 14),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            widget.authorProfile.userType,
                            style: TextStyle(
                              color: const Color(0xFFBE9D4F).withOpacity(0.9),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isLive && isMyPost(authorId: widget.authorProfile.userId, username: widget.authorProfile.username))
                      PopupMenuButton<String>(
                        tooltip: 'Post options',
                        padding: EdgeInsets.zero,
                        color: const Color(0xFF1E1E1E),
                        icon: const Icon(Icons.more_horiz, color: Colors.white, size: 22),
                        onSelected: (v) async {
                          if (v == 'edit') {
                            final updated = await editPostCaption(widget.post.id, _captionEdited ?? widget.post.caption);
                            if (updated != null && mounted) setState(() => _captionEdited = updated);
                          } else if (v == 'delete' && await confirmAndDeletePost(widget.post.id)) {
                            widget.onDeleted?.call();
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                                SizedBox(width: 10),
                                Text('Edit post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded, color: Color(0xFFE53935), size: 20),
                                SizedBox(width: 10),
                                Text('Delete post', style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    // Container(
                    //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    //   decoration: BoxDecoration(
                    //     color: Colors.white.withOpacity(0.08),
                    //     borderRadius: BorderRadius.circular(10),
                    //   ),
                    //   child: Text(
                    //     "${widget.postIndex + 1}/${widget.totalPosts}",
                    //     style: TextStyle(
                    //       color: Colors.white.withOpacity(0.6),
                    //       fontSize: 11,
                    //       fontWeight: FontWeight.w600,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),

              // 2. Media Area (Carousel / Video / Image) with Double-tap to Like
              GestureDetector(
                onDoubleTap: _triggerDoubleTapLike,
                child: SizedBox(
                  width: mediaWidth,
                  height: mediaWidth * 0.95,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CarouselSlider(
                        options: CarouselOptions(
                          height: mediaWidth * 0.95,
                          viewportFraction: 1.0,
                          enableInfiniteScroll: false,
                          onPageChanged: (index, reason) {
                            setState(() {
                              _currentCarouselIndex = index;
                            });
                          },
                        ),
                        items: widget.post.mediaList.asMap().entries.map((entry) {
                          final media = entry.value;
                          final isVideo = media["type"] == "video" ||
                              media["url"].toString().endsWith(".mp4") ||
                              widget.post.isVideo;

                          if (isVideo) {
                            return Container(
                              color: Colors.black,
                              child: AnimatedBuilder(
                                animation: FeedAudio.changes,
                                builder: (context, _) => FeedVideoPlayer(
                                  videoUrl: media["url"],
                                  autoPlay: _currentCarouselIndex == entry.key,
                                  isMuted: FeedAudio.effectiveMuted,
                                  isInteractive: true,
                                ),
                              ),
                            );
                          } else {
                            return PinchZoom(
                              child: SizedBox(
                                width: double.infinity,
                                child: FitPostImage(media["url"]?.toString()),
                              ),
                            );
                          }
                        }).toList(),
                      ),

                      // Speaker button on the video that is showing (tap to mute / unmute).
                      if (_currentCarouselIndex < widget.post.mediaList.length &&
                          (widget.post.mediaList[_currentCarouselIndex]["type"] == "video" ||
                              widget.post.mediaList[_currentCarouselIndex]["url"].toString().endsWith(".mp4")))
                        const Positioned(right: 8, bottom: 6, child: MuteButton()),

                      // Carousel Indicators
                      if (widget.post.mediaList.length > 1)
                        Positioned(
                          bottom: 12,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: widget.post.mediaList.asMap().entries.map((entry) {
                              return Container(
                                width: _currentCarouselIndex == entry.key ? 7 : 5,
                                height: _currentCarouselIndex == entry.key ? 7 : 5,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentCarouselIndex == entry.key
                                      ? const Color(0xFF0095F6)
                                      : Colors.white.withOpacity(0.5),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                      // Double-tap Animated Heart Pop
                      if (_showHeartAnimation)
                        const Icon(
                          Icons.favorite,
                          color: Colors.redAccent,
                          size: 90,
                        )
                            .animate()
                            .scale(
                              begin: const Offset(0.2, 0.2),
                              end: const Offset(1.3, 1.3),
                              duration: 250.ms,
                              curve: Curves.easeOutBack,
                            )
                            .then()
                            .fadeOut(duration: 300.ms, delay: 200.ms),
                    ],
                  ),
                ),
              ),

              // 3. Actions Row (Like, Comment, Share, Bookmark)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                child: Row(
                  children: [
                    TapScale(
                      onTap: _toggleLike,
                      // Padding enlarges the tap target (the icon alone is 26px) without moving the rest of the row.
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          _isLiked ? Icons.favorite : Icons.favorite_border_rounded,
                          color: _isLiked ? Colors.red : Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TapScale(
                      onTap: _openComments,
                      child: SvgPicture.asset("assets/feed/comment.svg",width: Get.width/18,height: Get.width/18,fit: BoxFit.cover,color: Colors.white,),
                    ),
                    const SizedBox(width: 16),
                    Center(
                      child: TapScale(
                        onTap: () {
                          Share.share(
                            "Check out this post by @${widget.authorProfile.username}: ${widget.post.captionHighlight} - ${widget.post.caption}",
                          );
                        },
                        child: SvgPicture.asset("assets/feed/share.svg",width: Get.width/18,height: Get.width/18,fit: BoxFit.cover,color: Colors.white,),
                      ),
                    ),
                    const Spacer(),
                    TapScale(
                      onTap: _toggleSave,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          _isSaved ? Icons.bookmark : Icons.bookmark_border_rounded,
                          color: _isSaved ? const Color(0xFFBE9D4F) : Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Likes count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => LikesBottomSheet(
                        likesCount: _likesCount,
                        postOwnerUsername: widget.authorProfile.username,
                        postId: _isLive ? widget.post.id : null,
                      ),
                    );
                  },
                  child: Text(
                    "${_formatLikes(_likesCount)} likes",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // 5. Caption
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "${widget.authorProfile.username} ",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      if (widget.post.captionHighlight.isNotEmpty)
                        TextSpan(
                          text: "${widget.post.captionHighlight} ",
                          style: const TextStyle(
                            color: Color(0xFFBE9D4F),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      TextSpan(
                        text: _captionEdited ?? widget.post.caption,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // 6. Comments trigger
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: GestureDetector(
                  onTap: _openComments,
                  child: Text(
                    "View all $_commentsLabel comments",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // 7. Time Ago
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: Text(
                  widget.post.timeAgo,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ),

              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
