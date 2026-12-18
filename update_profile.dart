import 'dart:io';

void main() async {
  final file = File('lib/HomeScreens/profile_page.dart');
  final lines = await file.readAsLines();

  int startVars = -1;
  int endVars = -1;
  int startBuild = -1;
  int endClass = -1;

  for (int i = 0; i < lines.length; i++) {
    if (lines[i].contains("int selectedTabIndex = 0;") && startVars == -1) startVars = i;
    if (lines[i].contains("void _toggleFollow() {") && endVars == -1) endVars = i - 1;
    if (lines[i].contains("Widget build(BuildContext context) {") && startBuild == -1) startBuild = i - 1;
    if (lines[i].contains("class PostDetailDialog extends StatefulWidget {") && endClass == -1) endClass = i - 3;
  }

  if (startVars == -1 || endVars == -1 || startBuild == -1 || endClass == -1) {
    print("Could not find line indices");
    print("startVars: $startVars, endVars: $endVars, startBuild: $startBuild, endClass: $endClass");
    exit(1);
  }

  final newVars = '''  int tabIndex = 0; // 0: POSTS, 1: REELS, 2: TAGGED/SAVED

  bool isFollowing = false;
  late int currentFollowersCount;

  @override
  void initState() {
    super.initState();
    profile = widget.userProfile ?? mockUserProfiles["johndoe_official"]!;
    currentFollowersCount = profile.rawFollowersCount;
  }

  @override
  void dispose() {
    super.dispose();
  }
''';

  final newBuild = '''  @override
  Widget build(BuildContext context) {
    final bool isOwn = widget.isCurrentUser;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(isOwn),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileHeader(),
                        _buildProfileBio(),
                        _buildActionButtons(isOwn),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverAppBarDelegate(
                      minHeight: 50.0,
                      maxHeight: 50.0,
                      child: Container(
                        color: Colors.black,
                        child: _buildTabBar(),
                      ),
                    ),
                  ),
                  SliverFillRemaining(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _buildTabContent(),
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

  PreferredSizeWidget _buildAppBar(bool isOwn) {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      title: Row(
        children: [
          if (widget.showBackButton)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Get.back(),
            ),
          if (!widget.showBackButton && !isOwn)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Get.back(),
            ),
          if (widget.showBackButton && !isOwn)
             const SizedBox(width: 8),
          const Icon(Icons.lock_outline, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            profile.username,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          if (isOwn)
            const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 20),
        ],
      ),
      actions: isOwn
          ? [
              IconButton(
                icon: const Icon(Icons.add_box_outlined, color: Colors.white, size: 26),
                onPressed: () {
                  Get.to(() => const NewPostPage(), transition: Transition.fadeIn);
                },
              ),
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                onPressed: _confirmLogout,
              ),
            ]
          : [
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white, size: 26),
                onPressed: () {
                  Share.share("Check out @\${profile.username}'s profile on Login VIP Network!");
                },
              ),
            ],
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TapScale(
            onTap: () => _openStoryViewer(context),
            child: AutoFlippingAvatar(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFFFBAA47), Color(0xFFD91A46), Color(0xFFA60F93)],
                      ),
                    ),
                  ),
                  Container(
                    width: 78,
                    height: 78,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
                  ),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(image: AssetImage(profile.userAvatar), fit: BoxFit.cover),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatColumn(profile.postsCount, "Posts"),
                _buildStatColumn(_formatFollowerCount(currentFollowersCount), "Followers"),
                _buildStatColumn(profile.followingCount, "Following"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileBio() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                profile.fullName,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  profile.userType,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            profile.bio,
            style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.3),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isOwn) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: isOwn
            ? [
                Expanded(
                  child: TapScale(
                    onTap: () {}, // Edit profile action
                    child: Container(
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text("Edit profile", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TapScale(
                    onTap: () {}, // Share profile action
                    child: Container(
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text("Share profile", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ]
            : [
                Expanded(
                  child: TapScale(
                    onTap: _toggleFollow,
                    child: Container(
                      height: 34,
                      decoration: BoxDecoration(
                        color: isFollowing ? Colors.white.withOpacity(0.15) : const Color(0xFF0095F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isFollowing ? "Following" : "Follow",
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TapScale(
                    onTap: () {}, // Message action
                    child: Container(
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text("Message", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Row(
      children: [
        Expanded(
          child: TapScale(
            onTap: () => setState(() => tabIndex = 0),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tabIndex == 0 ? Colors.white : Colors.transparent, width: 1)),
              ),
              child: Icon(Icons.grid_on, color: tabIndex == 0 ? Colors.white : Colors.white54, size: 26),
            ),
          ),
        ),
        Expanded(
          child: TapScale(
            onTap: () => setState(() => tabIndex = 1),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tabIndex == 1 ? Colors.white : Colors.transparent, width: 1)),
              ),
              child: Icon(Icons.video_library_outlined, color: tabIndex == 1 ? Colors.white : Colors.white54, size: 26),
            ),
          ),
        ),
        Expanded(
          child: TapScale(
            onTap: () => setState(() => tabIndex = 2),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tabIndex == 2 ? Colors.white : Colors.transparent, width: 1)),
              ),
              child: Icon(Icons.bookmark_border, color: tabIndex == 2 ? Colors.white : Colors.white54, size: 26),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent() {
    if (tabIndex == 0) return _buildPostsGrid();
    if (tabIndex == 1) return _buildReelsGrid();
    return _buildSavedEventsList();
  }

  Widget _buildPostsGrid() {
    if (profile.posts.isEmpty) {
      return const Center(
        child: Text("No Posts Yet", style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
      );
    }
    return GridView.builder(
      key: const PageStorageKey<String>('posts'),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1.5,
        mainAxisSpacing: 1.5,
      ),
      itemCount: profile.posts.length,
      itemBuilder: (context, index) {
        final post = profile.posts[index];
        final isVideoPost = post.hasVideo || post.thumbnail.endsWith(".mp4");
        final videoUrl = post.firstVideoUrl ?? (post.thumbnail.endsWith(".mp4") ? post.thumbnail : null);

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
                Image.asset(post.thumbnail, fit: BoxFit.cover),
              if (post.isCarousel)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(Icons.collections_rounded, color: Colors.white, size: 16),
                )
              else if (isVideoPost)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReelsGrid() {
    if (profile.reels.isEmpty) {
      return const Center(
        child: Text("No Reels Yet", style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
      );
    }
    return GridView.builder(
      key: const PageStorageKey<String>('reels'),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1.5,
        mainAxisSpacing: 1.5,
        childAspectRatio: 9 / 16,
      ),
      itemCount: profile.reels.length,
      itemBuilder: (context, index) {
        final reel = profile.reels[index];
        return TapScale(
          scaleTo: 0.98,
          onTap: () => _showReelViewer(context, index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(reel.thumbnailUrl, fit: BoxFit.cover),
              Positioned(
                bottom: 6,
                left: 6,
                child: Row(
                  children: [
                    const Icon(Icons.play_arrow_outlined, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(reel.views, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSavedEventsList() {
    if (profile.savedEvents.isEmpty) {
      return const Center(
        child: Text("No Saved Items Yet", style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
      );
    }
    return ListView.builder(
      key: const PageStorageKey<String>('saved'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: profile.savedEvents.length,
      itemBuilder: (context, index) {
        final item = profile.savedEvents[index];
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
              child: Image.asset(item["image"]!, width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Text(item["name"]!, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            subtitle: Text(item["location"]!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            trailing: const Icon(Icons.bookmark, color: Colors.white54, size: 20),
          ),
        );
      },
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  String _formatFollowerCount(int count) {
    if (count >= 1000000) {
      return '\${(count / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (count >= 1000) {
      return '\${(count / 1000).toStringAsFixed(1).replaceAll('.0', '')}K';
    }
    return count.toString();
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
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
''';

  final newLines = [
    ...lines.sublist(0, startVars),
    newVars,
    ...lines.sublist(endVars + 1, startBuild),
    newBuild,
    ...lines.sublist(endClass + 1)
  ];

  await file.writeAsString(newLines.join('\\n'));
  print('File updated successfully.');
}
