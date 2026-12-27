import 'dart:ui';
import 'dart:io';
import 'dart:async';
import 'dart:math' as math;

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:login/SocialScreens/new_post_page.dart';
import 'package:login/SocialScreens/user_posts_feed_page.dart';
import 'package:login/SocialScreens/user_story_page.dart';
import 'package:login/SocialScreens/user_profile_data.dart';
import 'package:login/SplashScreens/get_started_screen.dart';
import 'package:login/Utils/comment_bottom_sheet.dart';
import 'package:login/HomeScreens/edit_profile_page.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/HomeScreens/my_plan_page.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:login/HomeScreens/wishlist_page.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/SocialScreens/follow_list_page.dart';
import 'package:login/Utils/profile_refresh.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/api_client.dart';
import 'package:login/Services/session.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/user_avatar.dart';

class ProfilePage extends StatefulWidget {
  final UserProfileModel? userProfile;
  final bool isCurrentUser;
  final bool showBackButton;

  const ProfilePage({
    super.key,
    this.userProfile,
    this.isCurrentUser = true,
    this.showBackButton = false,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late UserProfileModel profile;
  int tabIndex = 0; // single tab now: POSTS (photos + videos together)

  bool isFollowing = false;
  late int currentFollowersCount;
  bool _loadingProfile = false;
  bool _followBusy = false;

  @override
  void initState() {
    super.initState();
    if (widget.userProfile != null) {
      profile = widget.userProfile!;
    } else if (widget.isCurrentUser) {
      // Start from the cached session user (if any), then refresh from the API.
      UserProfileModel? cached;
      final u = Session.user;
      if (u != null) {
        try {
          cached = userProfileFromJson(u);
        } catch (_) {
          cached = null;
        }
      }
      profile = cached ?? userProfileFromJson(<String, dynamic>{});
      _loadingProfile = cached == null;
    } else {
      profile = mockUserProfiles["advaith.srivatsa"]!;
    }
    currentFollowersCount = profile.rawFollowersCount;
    isFollowing = profile.isFollowing;
    if (widget.userProfile == null && widget.isCurrentUser) {
      _loadOwnProfile();
      // Reload quietly whenever my posts change (new post, delete, caption edit) - even while this tab is hidden.
      ProfileRefresh.version.addListener(_onProfileChanged);
    }
  }

  void _onProfileChanged() {
    if (mounted) _loadOwnProfile();
  }

  Future<void> _loadOwnProfile() async {
    try {
      final data = await Api.profile();
      if (!mounted) return;
      final fresh = userProfileFromJson(data);
      setState(() {
        profile = fresh;
        currentFollowersCount = fresh.rawFollowersCount;
        _loadingProfile = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingProfile = false);
      if (e is ApiException) {
        Get.snackbar('Profile', e.message,
            snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
      }
    }
  }

  @override
  void dispose() {
    ProfileRefresh.version.removeListener(_onProfileChanged);
    super.dispose();
  }

  Future<void> _toggleFollow() async {
    if (_followBusy) return;
    final wasFollowing = isFollowing;
    final prevCount = currentFollowersCount;
    // Optimistic update
    setState(() {
      isFollowing = !isFollowing;
      if (isFollowing) {
        currentFollowersCount++;
      } else {
        currentFollowersCount--;
      }
    });
    if (profile.userId.isEmpty) return; // local-only profile (no backend id)
    _followBusy = true;
    try {
      final res = await Api.toggleFollow(profile.userId);
      if (!mounted) return;
      final f = res['following'];
      final c = res['followersCount'];
      setState(() {
        if (f is bool) isFollowing = f;
        if (c is num) currentFollowersCount = c.toInt();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isFollowing = wasFollowing;
        currentFollowersCount = prevCount;
      });
      Get.snackbar('Follow', e is ApiException ? e.message : 'Could not update. Please try again.',
          snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      _followBusy = false;
    }
  }

  Future<void> _openUserPostsFeed(BuildContext context, int initialIndex) async {
    await Get.to(
      () =>
          UserPostsFeedPage(authorProfile: profile, initialIndex: initialIndex),
      transition: Transition.rightToLeftWithFade,
    );
    // The owner may have deleted posts in the viewer: refresh so the grid and post count are right.
    if (mounted && widget.userProfile == null && widget.isCurrentUser) _loadOwnProfile();
  }

  void _openStoryViewer(
    BuildContext context, {
    HighlightModel? highlight,
    int initialStoryIndex = 0,
  }) {
    Get.to(
      () => UserStoryPage(
        authorProfile: profile,
        highlight: highlight,
        initialStoryIndex: initialStoryIndex,
      ),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 250),
    );
  }

  void _showReelViewer(BuildContext context, int initialIndex) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "ReelViewer",
      barrierColor: Colors.black.withOpacity(0.95),
      pageBuilder: (context, anim1, anim2) {
        return ReelViewerDialog(
          reels: profile.reels,
          initialIndex: initialIndex,
          authorProfile: profile,
        );
      },
      transitionDuration: const Duration(milliseconds: 250),
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(opacity: anim1, child: child);
      },
    );
  }


  Future<void> _confirmDeleteAccount() async {
    var busy = false;
    final deleted = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            Widget bullet(String t) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6, right: 10),
                        child: Icon(Icons.circle, size: 5, color: Colors.white54),
                      ),
                      Expanded(child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.3))),
                    ],
                  ),
                );
            return PopScope(
              canPop: !busy, // no swipe-away / back while the request is running
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2)),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE53935).withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFE53935), size: 30),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Center(
                              child: Text(
                                'Delete Account?',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Center(
                              child: Text(
                                'This permanently deletes your Infinight Club account. This cannot be undone.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white, fontSize: 14, height: 1.35),
                              ),
                            ),
                            const SizedBox(height: 16),
                            bullet('Your profile, photo and posts'),
                            bullet('Your saved venues, events and posts'),
                            bullet('Your membership and activity linked to this account'),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: TapScale(
                                    onTap: busy ? null : () => Navigator.of(sheetContext).pop(false),
                                    child: Container(
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(busy ? 0.05 : 0.1),
                                        borderRadius: BorderRadius.circular(23),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Cancel',
                                        style: TextStyle(color: busy ? Colors.white38 : Colors.white, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TapScale(
                                    onTap: busy
                                        ? null
                                        : () async {
                                            setSheet(() => busy = true);
                                            try {
                                              await Api.deleteAccount();
                                              if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
                                            } catch (e) {
                                              setSheet(() => busy = false);
                                              Get.snackbar(
                                                'Delete account',
                                                e is ApiException ? e.message : 'Could not delete your account. Please try again.',
                                                snackPosition: SnackPosition.BOTTOM,
                                                colorText: Colors.white,
                                                backgroundColor: Colors.black87,
                                              );
                                            }
                                          },
                                    child: Container(
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE53935).withOpacity(busy ? 0.6 : 1),
                                        borderRadius: BorderRadius.circular(23),
                                      ),
                                      alignment: Alignment.center,
                                      child: busy
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                            )
                                          : const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (deleted == true) {
      Get.offAll(() => const GetStartedScreen(), transition: Transition.fadeIn);
    }
  }

  void _confirmLogout() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white38,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Log Out",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Are you sure you want to log out of your account?",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TapScale(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(23),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                "Cancel",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TapScale(
                            onTap: () async {
                              Navigator.of(context).pop();
                              await Api.logout();
                              Get.offAll(
                                () => const GetStartedScreen(),
                                transition: Transition.cupertinoDialog,
                              );
                            },
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE53935),
                                borderRadius: BorderRadius.circular(23),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                "Log Out",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }




  @override
  Widget build(BuildContext context) {
    final bool isOwn = widget.isCurrentUser;

    if (_loadingProfile) {
      return Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg2.jpeg'),
            fit: BoxFit.cover,
          ),
        ),
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: Colors.white),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg2.jpeg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(isOwn),
        body: SafeArea(
          top: false,
          bottom: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCoverAndAvatar().entrance(index: 0),
                        _buildIdentityBlock().entrance(index: 1),
                        _buildStatsRow().entrance(index: 2),
                        _buildActionButtons(isOwn).entrance(index: 3),
                        // "This month" stats card and "Recent nights" row are hidden on purpose.
                        _buildHighlightsRow(isOwn).entrance(index: 6),
                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverAppBarDelegate(
                      minHeight: 42.0,
                      maxHeight: 42.0,
                      child: Container(
                        color: Colors.black.withOpacity(0.7),
                        child: _buildTabBar(),
                      ).entrance(index: 4),
                    ),
                  ),
                  // Tab content is a sliver in the SAME scroll view (no nested
                  // scrollable), so scrolling back up always reaches the header.
                  _buildTabContent(),
                  // Breathing room under the last row so it can scroll clear of the floating bottom
                  // menu bar (shown only when this page is the Profile tab, not when pushed).
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: (widget.showBackButton ? 24.0 : 130.0) + MediaQuery.of(context).padding.bottom,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }

  /// A white icon on a dark round chip, so it stays readable on top of any cover photo.
  Widget _overCoverIcon(IconData icon, {double size = 22}) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: size),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isOwn) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      // No username here any more: the cover photo runs behind the bar and the buttons float on top of it.
      leadingWidth: 56,
      leading: (widget.showBackButton || !isOwn)
          ? Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                icon: _overCoverIcon(Icons.arrow_back_ios_new_rounded, size: 18),
                onPressed: () => Get.back(),
              ),
            )
          : null,
      actions: isOwn
          ? [
              PopupMenuButton<String>(
                icon: _overCoverIcon(Icons.menu),
                color: const Color(0xFF1E1E1E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'edit_profile') {
                    () async {
                      await Get.to(() => EditProfilePage(profile: profile));
                      if (mounted && widget.userProfile == null) _loadOwnProfile();
                    }();
                  } else if (value == 'wishlist') {
                    Get.to(() =>  WishlistPage(), transition: Transition.rightToLeft);
                  } else if (value == 'my_plan') {
                    Get.to(() => const MyPlanPage(), transition: Transition.rightToLeft);
                  } else if (value == 'logout') {
                    _confirmLogout();
                  } else if (value == 'delete_account') {
                    _confirmDeleteAccount();
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'edit_profile',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'EDIT PROFILE',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'my_plan',
                    child: Row(
                      children: [
                        Icon(Icons.diamond_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'MY PLAN',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'wishlist',
                    child: Row(
                      children: [
                        Icon(Icons.favorite_border_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'WISHLIST',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'delete_account',
                    child: Row(
                      children: [
                        Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'DELETE ACCOUNT',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'LOGOUT',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ]
          : [
              IconButton(
                icon: _overCoverIcon(Icons.more_horiz),
                onPressed: () {
                  Share.share(
                    "Check out @${profile.username}'s profile on Login VIP Network!",
                  );
                },
              ),
            ],
    );
  }

  // ------------------------------------------------------------------
  // Cover banner + avatar with a continuously rotating gold ring (the
  // screen's "live" cue) and a tier badge, in the style of the reference.
  // ------------------------------------------------------------------
  // Layout is computed, not guessed: the avatar overlaps the cover by
  // exactly half its own height (classic profile-banner composition),
  // and the box is sized to fit that overlap precisely. Nothing below
  // this widget can ever collide with it, at any avatar/ring size.
  static const double _coverHeight = 148;
  static const double _avatarSize = 108;

  Widget _buildCoverAndAvatar() {
    // The cover now also fills the area behind the status bar + the (transparent) app bar,
    // so everything below keeps exactly the same position as before.
    final double top = MediaQuery.of(context).padding.top + kToolbarHeight;
    return SizedBox(
      height: top + _coverHeight + _avatarSize / 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            // The user's own cover photo when they picked one, otherwise the default rooftop banner.
            child: AppImage(
              profile.coverImage.isNotEmpty ? profile.coverImage : 'assets/explore/club7.jpg',
              width: double.infinity,
              height: top + _coverHeight,
              fit: BoxFit.cover,
              alignment: profile.coverImage.isNotEmpty ? Alignment.center : Alignment.topCenter,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: top + _coverHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    Colors.transparent,
                    Colors.black.withOpacity(0.88),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          // Drifting sparkles — purely decorative, twinkle independently
          // so the banner never sits perfectly still.
          const Positioned(top: 18, right: 48, child: _Twinkle(delayMs: 0)),
          const Positioned(top: 44, right: 90, child: _Twinkle(delayMs: 700, small: true)),
          const Positioned(top: 24, left: 56, child: _Twinkle(delayMs: 1400)),
          Positioned(
            top: top + _coverHeight - _avatarSize / 2,
            child: TapScale(
              onTap: () => _openStoryViewer(context),
              child: SizedBox(
                width: _avatarSize,
                height: _avatarSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    _RotatingGoldRing(size: _avatarSize),
                    // Sized to sit just inside the thin ring's inner edge
                    // (was -22, leaving a wide black gap that made the
                    // whole ring read as thick).
                    // Backdrop exactly the size of the photo (only matters for transparent pictures); no visible border.
                    Container(
                      width: _avatarSize - 7,
                      height: _avatarSize - 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                      ),
                    ),
                    AutoFlippingAvatar(
                      child: GestureDetector(
                        // Own profile: tap the picture to open your status (Edit profile is in the menu).
                        onTap: widget.isCurrentUser ? () => openMyStatus() : null,
                        child: UserAvatar(
                          // Photo fills the whole ring (the ring is 2.6px thick): no black border around it.
                          size: _avatarSize - 7,
                          src: profile.userAvatar,
                          name: profile.fullName.isNotEmpty ? profile.fullName : profile.username,
                        ),
                      ),
                    ),
                    // Pulsing "active now" indicator.
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF3DDC84),
                          border: Border.all(color: Colors.black, width: 2.5),
                        ),
                      )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scaleXY(begin: 0.85, end: 1.12, duration: 900.ms, curve: Curves.easeInOut),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFF7E7A8), Color(0xFFE5C158), Color(0xFFB38728)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.45),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium_rounded, color: Colors.black, size: 13),
          const SizedBox(width: 6),
          Text(
            profile.tier.toUpperCase(),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 2200.ms, delay: 1000.ms, color: Colors.white.withOpacity(0.55));
  }

  Widget _buildStreakBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 5),
          Text(
            '${profile.nightsCount}-night streak',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesRow() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        _buildTierBadge(),
        // The "N-night streak" badge is hidden on purpose (it showed the night count).
      ],
    );
  }

  // ------------------------------------------------------------------
  // Name + verified mark, category line, website link.
  // ------------------------------------------------------------------
  Widget _buildIdentityBlock() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
      child: Column(
        children: [
          _buildBadgesRow().entrance(index: 0),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  profile.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.verified_rounded, color: Color(0xFF5AB6F2), size: 18),
            ],
          ),
          if (profile.category.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: profile.category
                  .split(RegExp(r'\s*[\u2022\u00b7]\s*'))
                  .where((t) => t.trim().isNotEmpty)
                  .map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withOpacity(0.16)),
                        ),
                        child: Text(
                          tag.trim(),
                          style: const TextStyle(
                            color: Color(0xFFB3B3B3),
                            fontSize: 11.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
          if (profile.website.isNotEmpty) ...[
            const SizedBox(height: 8),
            TapScale(
              onTap: () => Get.snackbar(
                'Nocturne',
                'Opening ${profile.website}',
                backgroundColor: Colors.black.withOpacity(0.85),
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.link_rounded, color: Color(0xFFD4AF37), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    profile.website,
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (profile.bio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                profile.bio,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // 4-column stats row (adds "Nights" to the original Posts/Followers/
  // Following) with thin dividers, matching the reference layout.
  // ------------------------------------------------------------------
  /// Opens the Followers / Following list of this profile (0 = Followers, 1 = Following).
  Future<void> _openFollowList(int tab) async {
    var id = profile.userId;
    if (id.isEmpty && widget.isCurrentUser) {
      final u = Session.user;
      id = (u?['id'] ?? u?['_id'] ?? '').toString();
    }
    if (id.isEmpty) return; // local-only demo profile: nothing to load
    await Get.to(
      () => FollowListPage(userId: id, username: profile.username, initialTab: tab),
      transition: Transition.rightToLeftWithFade,
    );
    // Follows may have changed in the list: refresh my own numbers.
    if (mounted && widget.userProfile == null && widget.isCurrentUser) _loadOwnProfile();
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: _CountUpStat(
              target: int.tryParse(profile.postsCount) ?? 0,
              label: "Posts",
            ),
          ),
          _statDivider(),
          Expanded(
            child: TapScale(
              onTap: () => _openFollowList(0),
              child: _CountUpStat(
                target: currentFollowersCount,
                label: "Followers",
                formatter: _formatFollowerCount,
              ),
            ),
          ),
          _statDivider(),
          Expanded(
            child: TapScale(
              onTap: () => _openFollowList(1),
              child: _CountUpStat(
                target: int.tryParse(profile.followingCount) ?? 0,
                label: "Following",
              ),
            ),
          ),
          // "Nights" stat is hidden on purpose (kept out of the profile).
        ],
      ),
    );
  }

  Widget _statDivider() => Container(
        width: 1,
        height: 30,
        color: Colors.white.withOpacity(0.12),
      );

  // Local, self-contained mock history — doesn't touch the shared
  // model, so nothing else that reads UserProfileModel is affected.
  static const List<Map<String, String>> _recentNights = [
    {"venue": "Juliet", "when": "Last night", "image": "assets/newVenueImages/juliet.jpg"},
    {"venue": "Pangeo", "when": "3 nights ago", "image": "assets/newVenueImages/pangeo.jpg"},
    {"venue": "Bastian Garden City", "when": "5 nights ago", "image": "assets/newVenueImages/Bastian-Garden-City.jpg"},
    {"venue": "Cavore by Sourberry", "when": "1 week ago", "image": "assets/newVenueImages/Cavore.jpg"},
    {"venue": "Sunburn Union", "when": "2 weeks ago", "image": "assets/newVenueImages/Sunburn-Union.jpg"},
  ];

  Widget _buildRecentNightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Row(
            children: [
              const Text(
                "Recent",
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 6),
              const Text(
                "nights",
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _recentNights.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final n = _recentNights[i];
              return Container(
                width: 132,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AppImage(
                        n["image"]!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat())
                        .shimmer(
                          duration: 2600.ms,
                          delay: Duration(milliseconds: 400 * i),
                          color: Colors.white.withOpacity(0.22),
                        ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            n["venue"]!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            n["when"]!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF9195A0), fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).entrance(index: i);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCompletionBox() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Complete your profile",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "80%",
                  style: TextStyle(
                    color: Color(0xFFC4A65E),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 6,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.8,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool isOwn) {
    if (isOwn) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: TapScale(
                onTap: () async {
                  await Get.to(() => EditProfilePage(profile: profile));
                  if (mounted && widget.userProfile == null) _loadOwnProfile();
                },
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF7E7A8), Color(0xFFE5C158), Color(0xFFB38728)],
                    ),
                    borderRadius: BorderRadius.circular(21),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD4AF37).withOpacity(0.35),
                        blurRadius: 16,
                        spreadRadius: -3,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "Edit profile",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: TapScale(
                onTap: () => Share.share(
                  "Check out @${profile.username}'s profile on Login VIP Network!",
                ),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: Colors.white.withOpacity(0.18)),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "Share profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            TapScale(
              onTap: () => Get.to(() => const MyPlanPage(), transition: Transition.rightToLeft),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.55)),
                ),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: Color(0xFFD4AF37), size: 15),
                    SizedBox(width: 4),
                    Text(
                      "VIP",
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: TapScale(
              onTap: _toggleFollow,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: isFollowing ? Colors.white.withOpacity(0.10) : null,
                  gradient: isFollowing
                      ? null
                      : const LinearGradient(
                          colors: [Color(0xFFF7E7A8), Color(0xFFE5C158), Color(0xFFB38728)],
                        ),
                  borderRadius: BorderRadius.circular(20),
                  border: isFollowing
                      ? Border.all(color: Colors.white.withOpacity(0.2))
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  isFollowing ? "Following" : "Follow",
                  style: TextStyle(
                    color: isFollowing ? Colors.white : Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // "This month" activity card — the animated bar chart is the second
  // continuous "live" motion cue on the screen.
  // ------------------------------------------------------------------
  Widget _buildMonthlyStatsCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "THIS MONTH",
                    style: TextStyle(
                      color: Color(0xFFB3B3B3),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    // monthlyNights (this month), NOT the lifetime
                    // nightsCount shown in the stats row above \u2014 those are
                    // two different numbers and must not be conflated.
                    "${profile.monthlyNights} nights \u00b7 ${profile.monthlyVenues} venues",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (profile.favouriteDj.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12),
                        children: [
                          const TextSpan(text: "Favourite DJ \u00b7 "),
                          TextSpan(
                            text: profile.favouriteDj,
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            _ActivityBars(values: profile.weeklyActivity),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Story highlights row — the model already carried this data; it was
  // simply never rendered before.
  // ------------------------------------------------------------------
  Widget _buildHighlightsRow(bool isOwn) {
    if (profile.highlights.isEmpty && !isOwn) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        height: 80,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            if (isOwn)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: TapScale(
                  onTap: () => Get.to(() => const NewPostPage()),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.white70, size: 26),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "New",
                        style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ...profile.highlights.map((h) {
              final i = profile.highlights.indexOf(h);
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: TapScale(
                  onTap: () => _openStoryViewer(context, highlight: h),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.4)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: AppImage(h.coverImage, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        h.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ).entrance(index: i.clamp(0, 4));
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final slot = constraints.maxWidth; // one tab = the full width
        return SizedBox(
          height: 42,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: (slot - 64) / 2, // short pill centred under the label
                bottom: 0,
                width: 64,
                height: 3,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF7E7A8), Color(0xFFE5C158), Color(0xFFB38728)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD4AF37).withOpacity(0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TapScale(
                      onTap: () => setState(() => tabIndex = 0),
                      child: SizedBox(
                        height: 42,
                        child: const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.grid_view_rounded, color: Color(0xFFE5C158), size: 18),
                              SizedBox(width: 8),
                              Text(
                                'POSTS',
                                style: TextStyle(
                                  color: Color(0xFFE5C158),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.6,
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
            ],
          ),
        );
      },
    );
  }

  Widget _tabIcon(IconData icon, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? const Color(0xFFD4AF37).withOpacity(0.14) : Colors.transparent,
      ),
      child: Icon(
        icon,
        color: active ? const Color(0xFFE5C158) : Colors.white54,
        size: active ? 24 : 22,
      ),
    );
  }

  Widget _buildTabContent() {
    // Photos and videos are one list (a video post shows a play icon in its corner).
    return _buildPostsGrid();
  }

  Widget _emptyTabSliver(String text) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPostsGrid() {
    if (profile.posts.isEmpty) return _emptyTabSliver("No Posts Yet");
    return SliverPadding(
      padding: const EdgeInsets.only(top: 12),
      sliver: SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1.5,
        mainAxisSpacing: 1.5,
      ),
      delegate: SliverChildBuilderDelegate(
      childCount: profile.posts.length,
      (context, index) {
        final post = profile.posts[index];
        final isVideoPost = post.hasVideo || post.thumbnail.endsWith(".mp4");
        final videoUrl =
            post.firstVideoUrl ??
            (post.thumbnail.endsWith(".mp4") ? post.thumbnail : null);

        return TapScale(
          scaleTo: 0.98,
          onTap: () => _openUserPostsFeed(context, index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isVideoPost && videoUrl != null)
                Container(
                  color: Colors.black,
                  child: FeedVideoPlayer(
                    videoUrl: videoUrl,
                    autoPlay: true,
                    isMuted: true,
                    isInteractive: false,
                    onTap: () => _openUserPostsFeed(context, index),
                  ),
                )
              else
                AppImage(post.thumbnail, fit: BoxFit.cover),
              if (post.isCarousel)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    Icons.collections_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                )
              else if (isVideoPost)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
            ],
          ),
        );
      },
      ),
      ),
    );
  }

  Widget _buildReelsGrid() {
    if (profile.reels.isEmpty) return _emptyTabSliver("No Reels Yet");
    return SliverPadding(
      padding: const EdgeInsets.only(top: 12),
      sliver: SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1.5,
        mainAxisSpacing: 1.5,
        childAspectRatio: 9 / 16,
      ),
      delegate: SliverChildBuilderDelegate(
      childCount: profile.reels.length,
      (context, index) {
        final reel = profile.reels[index];
        return TapScale(
          scaleTo: 0.98,
          onTap: () => _showReelViewer(context, index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(reel.thumbnailUrl, fit: BoxFit.cover),
              Positioned(
                bottom: 6,
                left: 6,
                child: Row(
                  children: [
                    const Icon(
                      Icons.play_arrow_outlined,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      reel.views,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      ),
      ),
    );
  }

  Widget _buildSavedEventsList() {
    final saved = <Map<String, String>>[...profile.savedEvents, ...profile.savedVenues];
    if (saved.isEmpty) return _emptyTabSliver("No Saved Items Yet");
    return SliverPadding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
      sliver: SliverList(
      delegate: SliverChildBuilderDelegate(
      childCount: saved.length,
      (context, index) {
        final item = saved[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AppImage(
                item["image"]!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              item["name"]!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              item["location"]!,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            trailing: const Icon(
              Icons.bookmark,
              color: Colors.white54,
              size: 20,
            ),
          ),
        );
      },
      ),
      ),
    );
  }

  String _formatFollowerCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll('.0', '')}K';
    }
    return count.toString();
  }
}

/// Counts up from 0 to [target] once, the first time it is laid out —
/// used on the four profile stats so the numbers feel alive rather
/// than sitting there static on every screen visit.
class _CountUpStat extends StatefulWidget {
  final int target;
  final String label;
  final String Function(int)? formatter;

  const _CountUpStat({required this.target, required this.label, this.formatter});

  @override
  State<_CountUpStat> createState() => _CountUpStatState();
}

class _CountUpStatState extends State<_CountUpStat> {
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: widget.target),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.formatter != null ? widget.formatter!(value) : value.toString(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A single twinkling sparkle used to give the cover banner a bit of
/// ambient motion. Several instances at staggered delays read as a
/// gentle, continuous shimmer rather than one obvious blinking icon.
class _Twinkle extends StatelessWidget {
  final int delayMs;
  final bool small;
  const _Twinkle({required this.delayMs, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome,
      color: const Color(0xFFF7E7A8).withOpacity(0.8),
      size: small ? 9 : 13,
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fadeIn(delay: Duration(milliseconds: delayMs), duration: 1400.ms)
        .then()
        .fadeOut(duration: 1400.ms);
  }
}


/// Continuously rotating gold conic-gradient ring behind the avatar —
/// the profile screen's primary "live" motion cue.
class _RotatingGoldRing extends StatefulWidget {
  final double size;
  const _RotatingGoldRing({required this.size});

  @override
  State<_RotatingGoldRing> createState() => _RotatingGoldRingState();
}

class _RotatingGoldRingState extends State<_RotatingGoldRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return Transform.rotate(
          angle: _c.value * 2 * math.pi,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: const _GoldRingPainter(strokeWidth: 2.6),
          ),
        );
      },
    );
  }
}

/// Draws the ring as an actual thin stroked circle (not a filled disc
/// masked by a backdrop) — the earlier version was a solid gradient disc
/// that only *looked* like a ring because a black circle covered most
/// of it, which is why it read as thick. This paints exactly the line
/// width asked for, at any avatar size.
class _GoldRingPainter extends CustomPainter {
  final double strokeWidth;
  const _GoldRingPainter({required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFB38728),
          Color(0xFFF7E7A8),
          Color(0xFFE5C158),
          Color(0xFFB38728),
          Colors.transparent,
          Colors.transparent,
          Color(0xFFB38728),
        ],
        stops: [0.0, 0.15, 0.3, 0.45, 0.6, 0.85, 1.0],
      ).createShader(rect);

    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      0,
      2 * math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldRingPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth;
}

/// Bar chart for the "This month" activity card. Bars grow from zero to
/// their target height once, staggered, the first time this widget is
/// laid out — a subtle "data coming alive" moment rather than a flat
/// static chart.
class _ActivityBars extends StatefulWidget {
  final List<double> values;
  const _ActivityBars({required this.values});

  @override
  State<_ActivityBars> createState() => _ActivityBarsState();
}

class _ActivityBarsState extends State<_ActivityBars> {
  bool _grown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _grown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    const maxHeight = 46.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(widget.values.length, (i) {
        final target = widget.values[i].clamp(0.12, 1.0);
        return Padding(
          padding: const EdgeInsets.only(left: 5),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 480 + i * 90),
            curve: Curves.easeOutCubic,
            width: 9,
            height: _grown ? maxHeight * target : 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xFFB38728), Color(0xFFF7E7A8)],
              ),
            ),
          ),
        );
      }),
    );
  }
}


class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });
  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => math.max(maxHeight, minHeight);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

// POST DETAIL VIEWER DIALOG
// -------------------------------------------------------------
class PostDetailDialog extends StatefulWidget {
  final PostGridItem post;
  final UserProfileModel authorProfile;

  const PostDetailDialog({
    super.key,
    required this.post,
    required this.authorProfile,
  });

  @override
  State<PostDetailDialog> createState() => _PostDetailDialogState();
}

class _PostDetailDialogState extends State<PostDetailDialog> {
  int currentIndex = 0;
  bool isLiked = false;
  bool isSaved = false;
  late int likesCount;

  @override
  void initState() {
    super.initState();
    likesCount = widget.post.likes;
  }

  void _toggleLike() {
    setState(() {
      if (isLiked) {
        likesCount--;
        isLiked = false;
      } else {
        likesCount++;
        isLiked = true;
      }
    });
    if (widget.post.id.isNotEmpty) {
      Api.toggleLike(widget.post.id).then((res) {
        if (!mounted) return;
        final c = res['likesCount'];
        final l = res['liked'];
        setState(() {
          if (c is num) likesCount = c.toInt();
          if (l is bool) isLiked = l;
        });
      }).catchError((_) {});
    }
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
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Post",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 8.0,
              ),
              child: Row(
                children: [
                  UserAvatar(
                    radius: 18,
                    src: widget.authorProfile.userAvatar,
                    name: widget.authorProfile.fullName.isNotEmpty ? widget.authorProfile.fullName : widget.authorProfile.username,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.authorProfile.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        widget.authorProfile.userType,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.white70),
                    onPressed: () {
                      Share.share(
                        "Post by @${widget.authorProfile.username} on Login VIP Network!",
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(
              height: Get.width,
              width: Get.width,
              child: Stack(
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: Get.width,
                      viewportFraction: 1.0,
                      enableInfiniteScroll: false,
                      onPageChanged: (index, reason) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                    ),
                    items: widget.post.mediaList.asMap().entries.map((entry) {
                      final media = entry.value;
                      final isVideo =
                          media["type"] == "video" ||
                          media["url"].toString().endsWith(".mp4") ||
                          widget.post.isVideo;
                      if (isVideo) {
                        return Container(
                          color: Colors.black,
                          child: FeedVideoPlayer(
                            videoUrl: media["url"],
                            autoPlay: currentIndex == entry.key,
                            isMuted: false,
                            isInteractive: true,
                          ),
                        );
                      } else {
                        return AppImage(
                          media["url"],
                          fit: BoxFit.cover,
                          width: double.infinity,
                        );
                      }
                    }).toList(),
                  ),
                  if (widget.post.mediaList.length > 1)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: widget.post.mediaList.asMap().entries.map((
                          entry,
                        ) {
                          return Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: currentIndex == entry.key
                                  ? const Color(0xFF0095F6)
                                  : Colors.white54,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 10.0,
              ),
              child: Row(
                children: [
                  TapScale(
                    onTap: _toggleLike,
                    child: Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? Colors.red : Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  TapScale(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const CommentBottomSheet(),
                      );
                    },
                    child: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),
                  TapScale(
                    onTap: () {
                      Share.share(
                        "Check out this post by @${widget.authorProfile.username}: ${widget.post.captionHighlight}",
                      );
                    },
                    child: const Icon(
                      Icons.send_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const Spacer(),
                  TapScale(
                    onTap: () {
                      setState(() {
                        isSaved = !isSaved;
                      });
                    },
                    child: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
              child: Text(
                "${_formatLikes(likesCount)} likes",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 6),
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
                    TextSpan(
                      text: "${widget.post.captionHighlight} ",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    TextSpan(
                      text: widget.post.caption,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// REEL VIEWER DIALOG
// -------------------------------------------------------------
class ReelViewerDialog extends StatefulWidget {
  final List<ReelItem> reels;
  final int initialIndex;
  final UserProfileModel authorProfile;

  const ReelViewerDialog({
    super.key,
    required this.reels,
    this.initialIndex = 0,
    required this.authorProfile,
  });

  @override
  State<ReelViewerDialog> createState() => _ReelViewerDialogState();
}

class _ReelViewerDialogState extends State<ReelViewerDialog> {
  late PageController _pageController;
  late int _currentIndex;
  final Map<String, bool> _likedReels = {};
  final Map<String, int> _likesCounts = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    for (var r in widget.reels) {
      _likedReels[r.id] = false;
      _likesCounts[r.id] = r.likes;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleLike(String id) {
    setState(() {
      final wasLiked = _likedReels[id] ?? false;
      _likedReels[id] = !wasLiked;
      _likesCounts[id] = (_likesCounts[id] ?? 0) + (!wasLiked ? 1 : -1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: _pageController,
        itemCount: widget.reels.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final reel = widget.reels[index];
          final isActive = _currentIndex == index;
          final isLiked = _likedReels[reel.id] ?? false;
          final likes = _likesCounts[reel.id] ?? reel.likes;

          return Stack(
            fit: StackFit.expand,
            children: [
              FeedVideoPlayer(
                videoUrl: reel.videoUrl,
                autoPlay: isActive,
                isMuted: false,
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black87],
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            "Reels",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              Get.to(
                                () => const NewPostPage(),
                                transition: Transition.fadeIn,
                              );
                            },
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    UserAvatar(
                                      radius: 16,
                                      src: widget.authorProfile.userAvatar,
                                      name: widget.authorProfile.fullName.isNotEmpty ? widget.authorProfile.fullName : widget.authorProfile.username,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      widget.authorProfile.username,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  reel.caption,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              TapScale(
                                onTap: () => _toggleLike(reel.id),
                                child: Column(
                                  children: [
                                    Icon(
                                      isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isLiked
                                          ? Colors.red
                                          : Colors.white,
                                      size: 30,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      likes.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              TapScale(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        const CommentBottomSheet(),
                                  );
                                },
                                child: Column(
                                  children: [
                                    SvgPicture.asset(
                                      "assets/feed/comment.svg",
                                      width: Get.width / 18,
                                      height: Get.width / 18,
                                      fit: BoxFit.cover,
                                      color: Colors.white,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Comments",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              TapScale(
                                onTap: () {
                                  Share.share(
                                    "Check out this VIP reel by @${widget.authorProfile.username}: ${reel.caption}",
                                  );
                                },
                                child: Column(
                                  children: [
                                    SvgPicture.asset(
                                      "assets/feed/share.svg",
                                      width: Get.width / 18,
                                      height: Get.width / 18,
                                      fit: BoxFit.cover,
                                      color: Colors.white,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Share",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------
// HELPER DATE INPUT FORMATTER
// -------------------------------------------------------------
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 8) {
      digits = digits.substring(0, 8);
    }
    String formatted = '';
    for (int i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '-';
      }
      formatted += digits[i];
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// -------------------------------------------------------------
// FEED & PROFILE VIDEO PLAYER
// -------------------------------------------------------------
class FeedVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool isMuted;
  final bool isInteractive;
  final VoidCallback? onTap;

  const FeedVideoPlayer({
    super.key,
    required this.videoUrl,
    this.autoPlay = true,
    this.isMuted = false,
    this.isInteractive = true,
    this.onTap,
  });

  @override
  State<FeedVideoPlayer> createState() => _FeedVideoPlayerState();
}

class _FeedVideoPlayerState extends State<FeedVideoPlayer> {
  late VideoPlayerController _controller;
  final RxBool _hasError = false.obs;
  final RxString _errorMsg = "".obs;
  final RxBool _isInitialized = false.obs;
  final RxBool _isPlaying = false.obs;

  @override
  void initState() {
    super.initState();

    void onInit() {
      if (!mounted) return;
      if (_controller.value.hasError) {
        _hasError.value = true;
        _errorMsg.value = _controller.value.errorDescription ?? "Unknown error";
      } else {
        _controller.setLooping(true);
        if (widget.isMuted) {
          _controller.setVolume(0);
        } else {
          _controller.setVolume(1.0);
        }
        if (widget.autoPlay) {
          _controller.play();
        }
        _isInitialized.value = true;
        _isPlaying.value = _controller.value.isPlaying;
      }
    }

    if (widget.videoUrl.startsWith('http')) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(fixMediaUrl(widget.videoUrl)))
        ..initialize().then((_) => onInit()).catchError((e) {
          if (mounted) {
            _hasError.value = true;
            _errorMsg.value = e.toString();
          }
        });
    } else {
      _controller = VideoPlayerController.asset(widget.videoUrl)
        ..initialize().then((_) => onInit()).catchError((e) {
          if (mounted) {
            _hasError.value = true;
            _errorMsg.value = e.toString();
          }
        });
    }
  }

  @override
  void didUpdateWidget(covariant FeedVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.value.isInitialized) {
      if (widget.isMuted != oldWidget.isMuted) {
        _controller.setVolume(widget.isMuted ? 0 : 1.0);
      }
      if (widget.autoPlay != oldWidget.autoPlay) {
        if (widget.autoPlay && !_controller.value.isPlaying) {
          _controller.play();
          _isPlaying.value = true;
        } else if (!widget.autoPlay && _controller.value.isPlaying) {
          _controller.pause();
          _isPlaying.value = false;
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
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
      Widget playerWidget = _isInitialized.value
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            )
          : const Center(
              child: CircularProgressIndicator(
                color: Colors.white60,
                strokeWidth: 2,
              ),
            );

      if (!widget.isInteractive) {
        playerWidget = IgnorePointer(child: playerWidget);
      }

      if (widget.onTap != null) {
        return GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: playerWidget,
        );
      }

      return playerWidget;
    });
  }
}

// -------------------------------------------------------------
// AUTO FLIPPING AVATAR (SLIDE TO FLIP + AUTO 5S)
// -------------------------------------------------------------
class AutoFlippingAvatar extends StatefulWidget {
  final Widget child;
  const AutoFlippingAvatar({super.key, required this.child});

  @override
  State<AutoFlippingAvatar> createState() => _AutoFlippingAvatarState();
}

class _AutoFlippingAvatarState extends State<AutoFlippingAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        if (_controller.value > 0.5) {
          _controller.animateBack(0.0, curve: Curves.easeInOut);
        } else {
          _controller.animateTo(1.0, curve: Curves.easeInOut);
        }
      }
    });
  }

  void _resetTimer() {
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragDown: (_) {
        _timer?.cancel(); // Pause auto flip while dragging
      },
      onHorizontalDragUpdate: (details) {
        _controller.value += details.delta.dx / 120;
      },
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! > 300) {
            _controller.animateTo(1.0, curve: Curves.easeInOut);
            _resetTimer();
            return;
          } else if (details.primaryVelocity! < -300) {
            _controller.animateBack(0.0, curve: Curves.easeInOut);
            _resetTimer();
            return;
          }
        }
        if (_controller.value > 0.5) {
          _controller.animateTo(1.0, curve: Curves.easeInOut);
        } else {
          _controller.animateBack(0.0, curve: Curves.easeInOut);
        }
        _resetTimer();
      },
      onHorizontalDragCancel: () {
        _resetTimer();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final angle = _controller.value * math.pi;
          final isBack = angle > math.pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: isBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: widget.child,
                  )
                : widget.child,
          );
        },
      ),
    );
  }
}