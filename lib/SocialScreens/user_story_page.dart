import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:login/SocialScreens/user_profile_data.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/user_avatar.dart';
import 'package:login/Utils/pinch_zoom.dart';
import 'package:share_plus/share_plus.dart';
import 'package:login/Utils/comment_bottom_sheet.dart';
import 'package:login/HomeScreens/profile_page.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/Utils/seen_stories.dart';
import 'package:login/Utils/feed_audio.dart';

/// One real status item: the photo of a post (the id lets the owner delete it).
class StoryItem {
  final String id;
  final String url;
  const StoryItem(this.id, this.url);
}

class UserStoryPage extends StatefulWidget {
  final UserProfileModel authorProfile;
  final HighlightModel? highlight;
  final int initialStoryIndex;

  /// The person's recent posts shown as their status. When given they replace the highlight/avatar fallback.
  final List<StoryItem>? storyItems;

  const UserStoryPage({
    super.key,
    required this.authorProfile,
    this.highlight,
    this.initialStoryIndex = 0,
    this.storyItems,
  });

  @override
  State<UserStoryPage> createState() => _UserStoryPageState();
}

class _UserStoryPageState extends State<UserStoryPage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late int _currentIndex;
  late List<String> _stories;
  List<StoryItem>? _items; // parallel to _stories when real posts are shown
  bool _isPaused = false;

  // Drag-down-to-close (the card follows the finger, like Instagram).
  double _dragY = 0;
  bool _dragging = false;
  bool _isLiked = false;
  final TextEditingController _msgController = TextEditingController();
  final List<String> _flyingEmojis = [];

  final List<String> _quickReactions = ["🔥", "❤️", "🍾", "🍸", "💎", "⚡", "👏"];

  @override
  void initState() {
    super.initState();

    if (widget.storyItems != null && widget.storyItems!.isNotEmpty) {
      _items = List<StoryItem>.of(widget.storyItems!);
      _stories = _items!.map((e) => e.url).toList();
    } else if (widget.highlight != null && widget.highlight!.storyImages.isNotEmpty) {
      _stories = List<String>.of(widget.highlight!.storyImages);
    } else {
      final combined = <String>[];
      for (final h in widget.authorProfile.highlights) {
        combined.addAll(h.storyImages);
      }
      _stories = combined.isNotEmpty
          ? combined
          : [widget.authorProfile.userAvatar];
    }

    _currentIndex = (widget.initialStoryIndex < _stories.length)
        ? widget.initialStoryIndex
        : 0;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });

    _animController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheNext();
      // Silence the feed videos underneath while this viewer is open (after the frame: never notify during build).
      if (mounted && !_feedSilenced) {
        _feedSilenced = true;
        FeedAudio.suppress.value++;
      }
    });
    _markCurrentSeen();
  }

  bool _feedSilenced = false;

  /// Each story counts as viewed the moment it is shown.
  void _markCurrentSeen() {
    final items = _items;
    if (items != null && _currentIndex >= 0 && _currentIndex < items.length) {
      SeenStories.markStorySeen(items[_currentIndex].id);
    }
  }

  /// Loads the next photo in the background so switching items is instant (no flash).
  void _precacheNext() {
    if (!mounted) return;
    for (final i in [_currentIndex + 1, _currentIndex - 1]) {
      if (i >= 0 && i < _stories.length) {
        precacheImage(appImageProvider(_stories[i]), context).catchError((_) {});
      }
    }
  }

  bool get _canDelete =>
      _items != null && isMyPost(authorId: widget.authorProfile.userId, username: widget.authorProfile.username);

  /// Owner deletes the status item on screen (= that post).
  Future<void> _deleteCurrent() async {
    if (_items == null || _currentIndex >= _items!.length) return;
    final item = _items![_currentIndex];
    _animController.stop();
    final ok = await confirmAndDeleteStory(item.id);
    if (!mounted) return;
    if (!ok) {
      _animController.forward();
      return;
    }
    setState(() {
      _items!.removeAt(_currentIndex);
      _stories.removeAt(_currentIndex);
      if (_currentIndex >= _stories.length) _currentIndex = _stories.length - 1;
    });
    if (_stories.isEmpty) {
      Navigator.of(context).pop(true);
      return;
    }
    _deletedAny = true;
    _animController.reset();
    _animController.forward();
    _precacheNext();
    _markCurrentSeen();
  }

  bool _deletedAny = false;

  @override
  void dispose() {
    if (_feedSilenced) {
      // Give the feed its sound back, but only once this page is fully gone (not mid-teardown).
      Future.microtask(() {
        if (FeedAudio.suppress.value > 0) FeedAudio.suppress.value--;
      });
    }
    _animController.dispose();
    _msgController.dispose();
    super.dispose();
  }

  void _nextStory() {
    if (_currentIndex < _stories.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _animController.reset();
      _animController.forward();
      _precacheNext();
      _markCurrentSeen();
    } else {
      Navigator.of(context).pop(_deletedAny);
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _animController.reset();
      _animController.forward();
      _precacheNext();
      _markCurrentSeen();
    } else {
      _animController.reset();
      _animController.forward();
    }
  }

  void _pauseStory() {
    setState(() {
      _isPaused = true;
    });
    _animController.stop();
  }

  void _resumeStory() {
    setState(() {
      _isPaused = false;
    });
    _animController.forward();
  }

  void _showCommentsBottomSheet() {
    _pauseStory();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CommentBottomSheet(
          postOwnerUsername: widget.authorProfile.username,
        ),
      ),
    ).then((_) {
      _resumeStory();
    });
  }

  void _sendReaction(String emoji) {
    setState(() {
      _flyingEmojis.add(emoji);
    });

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() {
          if (_flyingEmojis.isNotEmpty) {
            _flyingEmojis.removeAt(0);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final currentImage = _stories[_currentIndex];
    final String storyTitle = widget.highlight?.title ?? "VIP Story";

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragStart: (_) {
          _dragging = true;
          _animController.stop();
        },
        onVerticalDragUpdate: (d) {
          setState(() => _dragY = (_dragY + d.delta.dy).clamp(0.0, 600.0));
        },
        onVerticalDragEnd: (details) {
          final fast = (details.primaryVelocity ?? 0) > 700;
          if (_dragY > 120 || fast) {
            Navigator.of(context).pop(_deletedAny);
            return;
          }
          // Not far enough: glide back and carry on playing.
          setState(() {
            _dragging = false;
            _dragY = 0;
          });
          if (!_isPaused) _animController.forward();
        },
        onVerticalDragCancel: () {
          setState(() {
            _dragging = false;
            _dragY = 0;
          });
          if (!_isPaused) _animController.forward();
        },
        onLongPressStart: (_) => _pauseStory(),
        onLongPressEnd: (_) => _resumeStory(),
        child: AnimatedContainer(
          duration: _dragging ? Duration.zero : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transformAlignment: Alignment.center,
          transform: Matrix4.translationValues(0, _dragY, 0)..scale(1.0 - (_dragY / 1800).clamp(0.0, 0.3)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_dragY > 4 ? 22 : 0),
            child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Story Media Background
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: PinchZoom(
                key: ValueKey<String>(currentImage),
                onZoomStart: _pauseStory,
                onZoomEnd: _resumeStory,
                child: AppImage(
                  currentImage,
                  fit: BoxFit.cover,
                  width: size.width,
                  height: size.height,
                ),
              ),
            ),

            // Subtle Vignette Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black87,
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black87,
                  ],
                  stops: [0.0, 0.22, 0.75, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // 2. Gesture Tap Zones (Left/Right)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _previousStory,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _nextStory,
                  ),
                ),
              ],
            ),

            // 3. Top Progress Bars & Header (hidden during long press pause)
            if (!_isPaused)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Multi-segment progress indicators
                      Row(
                        children: List.generate(_stories.length, (index) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: index == _currentIndex
                                    ? AnimatedBuilder(
                                        animation: _animController,
                                        builder: (context, child) {
                                          return LinearProgressIndicator(
                                            value: _animController.value,
                                            backgroundColor: Colors.white.withOpacity(0.3),
                                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                            minHeight: 2.5,
                                          );
                                        },
                                      )
                                    : LinearProgressIndicator(
                                        value: index < _currentIndex ? 1.0 : 0.0,
                                        backgroundColor: Colors.white.withOpacity(0.3),
                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                        minHeight: 2.5,
                                      ),
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 10),

                      // Author Profile Header
                      Row(
                        children: [
                          TapScale(
                            onTap: () {
                              _pauseStory();
                              Get.to(
                                () => ProfilePage(
                                  userProfile: widget.authorProfile,
                                  isCurrentUser: false,
                                  showBackButton: true,
                                ),
                                transition: Transition.rightToLeftWithFade,
                              )?.then((_) => _resumeStory());
                            },
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(1.5),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [Color(0xFFBE9D4F), Color(0xFFD91A46)],
                                    ),
                                  ),
                                  child: UserAvatar(
                                    radius: 17,
                                    src: widget.authorProfile.userAvatar,
                                    name: widget.authorProfile.fullName.isNotEmpty ? widget.authorProfile.fullName : widget.authorProfile.username,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          widget.authorProfile.username,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.verified, color: Color(0xFF0095F6), size: 14),
                                        const SizedBox(width: 6),
                                        Text(
                                          "2h",
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.65),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      storyTitle,
                                      style: const TextStyle(
                                        color: Color(0xFFBE9D4F),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (_canDelete)
                            PopupMenuButton<String>(
                              tooltip: 'Status options',
                              color: const Color(0xFF1E1E1E),
                              icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 22),
                              onOpened: () => _animController.stop(),
                              onCanceled: () => _animController.forward(),
                              onSelected: (v) {
                                if (v == 'delete') {
                                  _deleteCurrent();
                                } else {
                                  _animController.forward();
                                  Share.share("Check out @${widget.authorProfile.username}'s story on Login VIP Network!");
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem<String>(
                                  value: 'share',
                                  child: Row(children: [
                                    Icon(Icons.ios_share_rounded, color: Colors.white, size: 20),
                                    SizedBox(width: 10),
                                    Text('Share', style: TextStyle(color: Colors.white)),
                                  ]),
                                ),
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Row(children: [
                                    Icon(Icons.delete_outline_rounded, color: Color(0xFFE53935), size: 20),
                                    SizedBox(width: 10),
                                    Text('Delete status', style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w600)),
                                  ]),
                                ),
                              ],
                            )
                          else
                            TapScale(
                              onTap: () {
                                Share.share(
                                  "Check out @${widget.authorProfile.username}'s story on Login VIP Network!",
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(Icons.more_vert_rounded, color: Colors.white, size: 22),
                              ),
                            ),
                          TapScale(
                            onTap: () => Navigator.of(context).pop(_deletedAny),
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(Icons.close_rounded, color: Colors.white, size: 26),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            // 4. Flying Emoji Reactions Pop
            ..._flyingEmojis.map((emoji) {
              return Positioned(
                bottom: 120,
                right: 30,
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 56),
                )
                    .animate()
                    .moveY(begin: 0, end: -350, duration: 1200.ms, curve: Curves.easeOutCubic)
                    .scale(begin: const Offset(0.4, 0.4), end: const Offset(1.5, 1.5), duration: 600.ms)
                    .fadeOut(delay: 700.ms, duration: 500.ms),
              );
            }),

            // 5. Bottom Interactive Reply Bar
            if (!_isPaused)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Quick Emoji Reactions Row
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _quickReactions.map((emoji) {
                              return TapScale(
                                onTap: () => _sendReaction(emoji),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white24, width: 0.8),
                                  ),
                                  child: Text(emoji, style: const TextStyle(fontSize: 18)),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Message Input & Actions
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(color: Colors.white24, width: 0.8),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _msgController,
                                            onTap: _pauseStory,
                                            onSubmitted: (_) {
                                              _resumeStory();
                                              _msgController.clear();
                                              _sendReaction("🔥");
                                            },
                                            style: const TextStyle(color: Colors.white, fontSize: 13),
                                            decoration: InputDecoration(
                                              hintText: "Add comments to ${widget.authorProfile.username}...",
                                              hintStyle: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                                              border: InputBorder.none,
                                              isDense: true,
                                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: SvgPicture.asset("assets/feed/share.svg",width: Get.width/18,height: Get.width/18,fit: BoxFit.cover,color: Colors.white,),
                                          onPressed: () {
                                            if (_msgController.text.trim().isNotEmpty) {
                                              _msgController.clear();
                                              _resumeStory();
                                              _sendReaction("🔥");
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TapScale(
                              onTap: () {
                                setState(() {
                                  _isLiked = !_isLiked;
                                });
                                if (_isLiked) {
                                  _sendReaction("❤️");
                                }
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: Icon(
                                  _isLiked ? Icons.favorite : Icons.favorite_border_rounded,
                                  color: _isLiked ? Colors.red : Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            TapScale(
                              onTap: _showCommentsBottomSheet,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            TapScale(
                              onTap: () {
                                Share.share(
                                  "Check out @${widget.authorProfile.username}'s story on Login VIP Network!",
                                );
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: Center(child: SvgPicture.asset("assets/feed/share.svg",width: Get.width/22,height: Get.width/22,fit: BoxFit.contain,color: Colors.white,)),
                              ),
                            ),
                          ],
                        ),
                      ],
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
}
