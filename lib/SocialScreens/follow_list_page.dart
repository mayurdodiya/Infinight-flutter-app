import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/session.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/Utils/user_avatar.dart';

/// Followers / Following of one person, as two tabs. Tap a row to open that profile;
/// the button on each row follows / unfollows.
class FollowListPage extends StatefulWidget {
  final String userId;
  final String username;

  /// 0 = Followers, 1 = Following
  final int initialTab;

  const FollowListPage({super.key, required this.userId, required this.username, this.initialTab = 0});

  @override
  State<FollowListPage> createState() => _FollowListPageState();
}

class _FollowListPageState extends State<FollowListPage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initialTab.clamp(0, 1));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(image: AssetImage('assets/bg2.jpeg'), fit: BoxFit.cover),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.4),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Get.back(),
          ),
          title: Text(
            widget.username,
            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabs,
            indicatorColor: const Color(0xFFE5C158),
            indicatorWeight: 3,
            labelColor: const Color(0xFFE5C158),
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 13),
            tabs: const [Tab(text: 'FOLLOWERS'), Tab(text: 'FOLLOWING')],
          ),
        ),
        body: TabBarView(
          controller: _tabs,
          children: [
            _FollowTab(userId: widget.userId, followers: true),
            _FollowTab(userId: widget.userId, followers: false),
          ],
        ),
      ),
    );
  }
}

class _FollowTab extends StatefulWidget {
  final String userId;
  final bool followers;
  const _FollowTab({required this.userId, required this.followers});

  @override
  State<_FollowTab> createState() => _FollowTabState();
}

class _FollowTabState extends State<_FollowTab> with AutomaticKeepAliveClientMixin {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  bool _error = false;
  final Set<String> _busy = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final rows = widget.followers ? await Api.followers(widget.userId) : await Api.following(widget.userId);
      if (!mounted) return;
      setState(() {
        _rows = rows.map((e) => Map<String, dynamic>.from(e)).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  String get _myId {
    final u = Session.user;
    return (u?['id'] ?? u?['_id'] ?? '').toString();
  }

  Future<void> _toggle(Map<String, dynamic> row) async {
    final id = (row['id'] ?? '').toString();
    if (id.isEmpty || _busy.contains(id)) return;
    _busy.add(id);
    final was = row['isFollowing'] == true;
    setState(() => row['isFollowing'] = !was); // instant, rolled back if the server refuses
    try {
      final res = await Api.toggleFollow(id);
      if (mounted && res['following'] is bool) setState(() => row['isFollowing'] = res['following'] as bool);
    } catch (e) {
      if (mounted) setState(() => row['isFollowing'] = was);
      showApiError(e, 'Could not update follow');
    } finally {
      _busy.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const Center(child: CircularProgressIndicator(color: Colors.white));
    if (_error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load the list', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            TextButton(onPressed: _load, child: const Text('Retry', style: TextStyle(color: Colors.white))),
          ],
        ),
      );
    }
    if (_rows.isEmpty) {
      return Center(
        child: Text(
          widget.followers ? 'No followers yet' : 'Not following anyone yet',
          style: const TextStyle(color: Colors.white54, fontSize: 15),
        ),
      );
    }
    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: Colors.black87,
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        itemCount: _rows.length,
        itemBuilder: (context, i) {
          final row = _rows[i];
          final id = (row['id'] ?? '').toString();
          final isMe = id == _myId;
          final username = (row['username'] ?? '').toString();
          final name = (row['name'] ?? row['fullName'] ?? '').toString();
          final following = row['isFollowing'] == true;
          return TapScale(
            scaleTo: 0.99,
            onTap: isMe ? null : () => openUserProfile(userId: id, username: username),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  UserAvatar(radius: 24, src: (row['avatar'] ?? row['userAvatar'] ?? '').toString(), name: name.isNotEmpty ? name : username),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(username, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700)),
                        if (name.isNotEmpty)
                          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  if (!isMe)
                    TapScale(
                      onTap: () => _toggle(row),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: following ? Colors.white.withOpacity(0.1) : const Color(0xFF0095F6),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: following ? Colors.white24 : Colors.transparent),
                        ),
                        child: Text(
                          following ? 'Following' : 'Follow',
                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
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
}
