import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/Services/api.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'app_image.dart';
import 'user_avatar.dart';
import 'motion.dart';

class LikeUserItem {
  final String id;
  final bool isSelf;
  final String username;
  final String fullName;
  final String userAvatar;
  final String userType;
  final bool isVerified;
  bool isFollowing;

  LikeUserItem({
    this.id = '',
    this.isSelf = false,
    required this.username,
    required this.fullName,
    required this.userAvatar,
    required this.userType,
    this.isVerified = false,
    this.isFollowing = false,
  });
}

class LikesBottomSheet extends StatefulWidget {
  final int? likesCount;
  final String? postOwnerUsername;
  final String? postId;

  const LikesBottomSheet({
    super.key,
    this.likesCount,
    this.postOwnerUsername,
    this.postId,
  });

  @override
  State<LikesBottomSheet> createState() => _LikesBottomSheetState();
}

class _LikesBottomSheetState extends State<LikesBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  late List<LikeUserItem> _allUsers;
  late List<LikeUserItem> _filteredUsers;
  bool _loading = false;

  Future<void> _loadLikes() async {
    final postId = widget.postId;
    if (postId == null || postId.isEmpty) return;
    _loading = true;
    try {
      final rows = await Api.likes(postId);
      if (!mounted) return;
      final items = rows.map((u) {
        final name = (u['name'] ?? u['fullName'] ?? '').toString();
        return LikeUserItem(
          id: (u['id'] ?? '').toString(),
          isSelf: u['isSelf'] == true,
          username: (u['username'] ?? '').toString(),
          fullName: name,
          userAvatar: (u['avatar'] ?? u['userAvatar'] ?? '').toString(),
          userType: (u['userType'] ?? '').toString(),
          isVerified: true,
          isFollowing: u['isFollowing'] == true,
        );
      }).toList();
      setState(() {
        _allUsers = items;
        _loading = false;
      });
      _onSearchChanged();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showApiError(e);
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    _allUsers = [];
    _loadLikes();
    _filteredUsers = List.from(_allUsers);
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredUsers = List.from(_allUsers);
      } else {
        _filteredUsers = _allUsers.where((user) {
          return user.username.toLowerCase().contains(_searchQuery) ||
              user.fullName.toLowerCase().contains(_searchQuery);
        }).toList();
      }
    });
  }

  String _formatNumber(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll('.0', '')}k';
    }
    return count.toString();
  }

  Future<void> _toggleFollow(LikeUserItem user) async {
    if (user.isSelf) return;
    final previous = user.isFollowing;
    setState(() {
      user.isFollowing = !previous;
    });
    if (user.id.isEmpty) return;
    try {
      final res = await Api.toggleFollow(user.id);
      if (!mounted) return;
      if (res['following'] is bool) {
        setState(() {
          user.isFollowing = res['following'] as bool;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        user.isFollowing = previous;
      });
      showApiError(e);
    }
  }

  void _openUserProfile(LikeUserItem user) {
    // Dismiss bottom sheet and navigate to user profile
    Navigator.of(context).pop();
    openUserProfile(userId: user.id, username: user.username);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.75,
      decoration: const BoxDecoration(
        color: Color(0xFF121212), // Instagram Dark theme background
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Drag handle & Header
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Likes",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
              if (widget.likesCount != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _formatNumber(widget.likesCount!),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withOpacity(0.12), height: 1),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF262626),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: _searchController,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: "Search",
                  hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[500], size: 20),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 38,
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 38,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? GestureDetector(
                          onTap: () => _searchController.clear(),
                          child: Container(
                            color: Colors.transparent,
                            child: Icon(Icons.cancel, color: Colors.grey[500], size: 16),
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.only(right: 16),
                ),
              ),
            ),
          ),

          // User List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : _filteredUsers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, color: Colors.grey[600], size: 48),
                        const SizedBox(height: 8),
                        Text(
                          "No users found",
                          style: TextStyle(color: Colors.grey[400], fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: _filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      return _buildUserTile(user);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTile(LikeUserItem user) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          // Avatar with subtle ring
          TapScale(
            onTap: () => _openUserProfile(user),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: user.userType.contains("Platinum") || user.userType.contains("Titanium") || user.userType.contains("Founding")
                    ? const LinearGradient(
                        colors: [Color(0xFFBE9D4F), Color(0xFFD91A46), Color(0xFFA60F93)],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      )
                    : null,
                color: Colors.white24,
              ),
              child: UserAvatar(
                radius: 22,
                src: user.userAvatar,
                name: user.fullName.isNotEmpty ? user.fullName : user.username,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // User Details Column
          Expanded(
            child: TapScale(
              onTap: () => _openUserProfile(user),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, color: Color(0xFF0095F6), size: 14),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.fullName,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.userType,
                    style: TextStyle(
                      color: const Color(0xFFBE9D4F).withOpacity(0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Follow / Following Action Button
          if (!user.isSelf)
          TapScale(
            onTap: () => _toggleFollow(user),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 95,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: user.isFollowing
                    ? const Color(0xFF262626)
                    : const Color(0xFF0095F6),
                borderRadius: BorderRadius.circular(8),
                border: user.isFollowing
                    ? Border.all(color: Colors.white.withOpacity(0.15))
                    : null,
              ),
              child: Text(
                user.isFollowing ? "Following" : "Follow",
                style: TextStyle(
                  color: user.isFollowing ? Colors.white : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
