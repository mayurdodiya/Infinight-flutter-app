import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/session.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'app_image.dart';
import 'user_avatar.dart';
import 'motion.dart';

class CommentItem {
  String id;
  final String userId;
  final String? parentId;
  final String username;
  final String userAvatar;
  final String text;
  final String timeAgo;
  final bool isVerified;
  int likesCount;
  bool isLiked;
  List<CommentItem> replies;
  bool showReplies;

  CommentItem({
    required this.id,
    this.userId = '',
    this.parentId,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.timeAgo,
    this.isVerified = false,
    this.likesCount = 0,
    this.isLiked = false,
    List<CommentItem>? replies,
    this.showReplies = false,
  }) : replies = replies ?? [];
}

String _str(dynamic v) => v == null ? '' : v.toString();

CommentItem commentItemFromJson(Map<String, dynamic> j, {String? parentId}) {
  final user = j['user'] is Map ? Map<String, dynamic>.from(j['user'] as Map) : <String, dynamic>{};
  final id = _str(j['id'] ?? j['_id']);
  final likes = j['likesCount'];
  return CommentItem(
    id: id,
    userId: _str(user['id'] ?? j['userId']),
    parentId: parentId,
    username: _str(j['username'] ?? user['username']),
    userAvatar: _str(j['userAvatar'] ?? user['avatar'] ?? user['userAvatar']),
    text: _str(j['text'] ?? j['description']),
    timeAgo: _str(j['timeAgo']).isEmpty ? 'Just now' : _str(j['timeAgo']),
    isVerified: true,
    likesCount: likes is num ? likes.toInt() : 0,
    isLiked: j['isLiked'] == true,
    replies: (j['replies'] as List? ?? const [])
        .map((e) => commentItemFromJson(Map<String, dynamic>.from(e as Map), parentId: id))
        .toList(),
  );
}

class CommentBottomSheet extends StatefulWidget {
  final String? postOwnerUsername;
  final String? commentsCount;
  final String? postId;

  /// Reports the total number of comments (incl. replies) after load / add / delete.
  final ValueChanged<int>? onCountChanged;

  const CommentBottomSheet({
    super.key,
    this.postOwnerUsername,
    this.commentsCount,
    this.postId,
    this.onCountChanged,
  });

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  late TabController _tabController;
  
  bool _isTyping = false;
  bool _loadingComments = false;
  bool _loadingLikes = false;
  bool _sending = false;

  bool get _live => widget.postId != null && widget.postId!.isNotEmpty;
  String get _myId => _str(Session.user?['id']);
  String get _myAvatar {
    // Empty when the user has no photo: the UI then shows their initial.
    return _str(Session.user?['avatar'] ?? Session.user?['userAvatar']);
  }
  String get _myUsername {
    final u = _str(Session.user?['username']);
    return u.isEmpty ? 'you' : u;
  }
  String? _replyingToUsername;
  String? _replyingToCommentId;

  final List<String> _quickEmojis = ['❤️', '🙌', '🔥', '👏', '😢', '😍', '😮', '😂'];

  // Initial realistic comments data
  late List<CommentItem> _comments;
  
  // Dummy likes data
  final List<Map<String, dynamic>> _likes = [
    {"username": "aarav.mehta", "userAvatar": "assets/feed/feed1.jpg", "name": "Aarav Mehta", "isFollowing": false},
    {"username": "maya.singh", "userAvatar": "assets/feed/feed2.jpg", "name": "Maya Singh", "isFollowing": false},
    {"username": "rohan.dj", "userAvatar": "assets/feed/feed3.jpg", "name": "Rohan DJ", "isFollowing": false},
    {"username": "isha.kapoor", "userAvatar": "assets/feed/feed2.jpg", "name": "Isha Kapoor", "isFollowing": false},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    _commentController.addListener(_onTextChanged);
    _comments = _live ? <CommentItem>[] : [
      CommentItem(
        id: "c1",
        username: "aarav.mehta",
        userAvatar: "assets/feed/feed1.jpg",
        text: "The bass drop in this club was unbelievable! 🔥🔊",
        timeAgo: "2h",
        isVerified: true,
        likesCount: 342,
        isLiked: true,
        showReplies: true,
        replies: [
          CommentItem(
            id: "c1_r1",
            username: "maya.singh",
            userAvatar: "assets/feed/feed2.jpg",
            text: "Totally agree! Unforgettable night 🎉",
            timeAgo: "1h",
            likesCount: 24,
            isLiked: false,
          ),
          CommentItem(
            id: "c1_r2",
            username: "rohan.dj",
            userAvatar: "assets/feed/feed3.jpg",
            text: "Track ID at 0:15 was insane 🎛️",
            timeAgo: "45m",
            likesCount: 18,
            isLiked: true,
          ),
        ],
      ),
      CommentItem(
        id: "c2",
        username: "isha.kapoor",
        userAvatar: "assets/feed/feed2.jpg",
        text: "Golden lights aesthetic on point 💫✨",
        timeAgo: "4h",
        isVerified: true,
        likesCount: 189,
        isLiked: false,
        replies: [
          CommentItem(
            id: "c2_r1",
            username: "vikram.s",
            userAvatar: "assets/feed/feed3.jpg",
            text: "Thanks! Lighting crew killed it 🔥",
            timeAgo: "3h",
            likesCount: 12,
            isLiked: false,
          ),
        ],
      ),
      CommentItem(
        id: "c3",
        username: "vikram.s",
        userAvatar: "assets/feed/feed3.jpg",
        text: "What camera setup are you using for these night shots?",
        timeAgo: "5h",
        isVerified: false,
        likesCount: 45,
        isLiked: false,
      ),
      CommentItem(
        id: "c4",
        username: "simran.k",
        userAvatar: "assets/feed/feed1.jpg",
        text: "Need to visit this venue ASAP 😍🍹",
        timeAgo: "8h",
        isVerified: false,
        likesCount: 92,
        isLiked: true,
      ),
      CommentItem(
        id: "c5",
        username: "karan_beats",
        userAvatar: "assets/feed/feed2.jpg",
        text: "Friday night vibes strictly hit different!",
        timeAgo: "12h",
        isVerified: false,
        likesCount: 28,
        isLiked: false,
      ),
    ];
    if (_live) {
      _likes.clear();
      _loadComments();
      _loadLikes();
    }
  }

  int _totalCount() {
    var n = 0;
    for (final c in _comments) {
      n += 1 + c.replies.length;
    }
    return n;
  }

  void _notifyCount() {
    widget.onCountChanged?.call(_totalCount());
  }

  Future<void> _loadComments() async {
    _loadingComments = true;
    try {
      final rows = await Api.comments(widget.postId!);
      if (!mounted) return;
      setState(() {
        _comments = rows.map((e) => commentItemFromJson(e)).toList();
        _loadingComments = false;
      });
      _notifyCount();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingComments = false);
      showApiError(e);
    }
  }

  Future<void> _loadLikes() async {
    _loadingLikes = true;
    try {
      final rows = await Api.likes(widget.postId!);
      if (!mounted) return;
      setState(() {
        _likes
          ..clear()
          ..addAll(rows.map((u) => <String, dynamic>{
                'id': _str(u['id']),
                'username': _str(u['username']),
                'userAvatar': _str(u['avatar'] ?? u['userAvatar']),
                'name': _str(u['name'] ?? u['fullName']),
                'isFollowing': u['isFollowing'] == true,
                'isSelf': u['isSelf'] == true,
              }));
        _loadingLikes = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingLikes = false);
      showApiError(e);
    }
  }

  Future<void> _toggleFollowLike(Map<String, dynamic> like) async {
    final previous = like['isFollowing'] == true;
    setState(() {
      like['isFollowing'] = !previous;
    });
    final id = _str(like['id']);
    if (id.isEmpty) return;
    try {
      final res = await Api.toggleFollow(id);
      if (!mounted) return;
      if (res['following'] is bool) {
        setState(() {
          like['isFollowing'] = res['following'] as bool;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        like['isFollowing'] = previous;
      });
      showApiError(e);
    }
  }

  void _onTextChanged() {
    final hasText = _commentController.text.trim().isNotEmpty;
    if (hasText != _isTyping) {
      setState(() {
        _isTyping = hasText;
      });
    }
  }

  void _insertEmoji(String emoji) {
    final text = _commentController.text;
    final selection = _commentController.selection;
    if (selection.start >= 0 && selection.end >= selection.start) {
      final newText = text.replaceRange(selection.start, selection.end, emoji);
      _commentController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start + emoji.length),
      );
    } else {
      _commentController.text = text + emoji;
      _commentController.selection = TextSelection.collapsed(offset: _commentController.text.length);
    }
  }

  void _startReply(String username, String commentId) {
    setState(() {
      _replyingToUsername = username;
      _replyingToCommentId = commentId;
    });
    _commentFocusNode.requestFocus();
    if (!_commentController.text.contains("@$username")) {
      _commentController.text = "@$username ";
      _commentController.selection = TextSelection.collapsed(offset: _commentController.text.length);
    }
  }

  void _cancelReply() {
    setState(() {
      _replyingToUsername = null;
      _replyingToCommentId = null;
    });
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _sending) return;
    final parentId = _replyingToCommentId;

    final newComment = CommentItem(
      id: "tmp_${DateTime.now().millisecondsSinceEpoch}",
      userId: _myId,
      parentId: parentId,
      username: _myUsername,
      userAvatar: _myAvatar,
      text: text,
      timeAgo: "Just now",
      isVerified: false,
      likesCount: 0,
      isLiked: false,
    );

    setState(() {
      if (parentId != null) {
        // Find targeted parent comment
        for (var c in _comments) {
          if (c.id == parentId) {
            c.replies.add(newComment);
            c.showReplies = true;
            break;
          }
        }
      } else {
        _comments.insert(0, newComment);
      }
      _commentController.clear();
      _replyingToUsername = null;
      _replyingToCommentId = null;
    });

    FocusScope.of(context).unfocus();
    if (!_live) return;

    _sending = true;
    try {
      final res = await Api.addComment(widget.postId!, text, parentId: parentId);
      final realId = _str(res['id'] ?? res['_id']);
      if (realId.isNotEmpty) newComment.id = realId;
      _sending = false;
      if (!mounted) return;
      setState(() {});
      _notifyCount();
    } catch (e) {
      _sending = false;
      if (!mounted) return;
      setState(() {
        _comments.remove(newComment);
        for (final c in _comments) {
          c.replies.remove(newComment);
        }
        _commentController.text = text;
      });
      showApiError(e);
    }
  }

  Future<void> _toggleLike(CommentItem item) async {
    final wasLiked = item.isLiked;
    final prevCount = item.likesCount;
    setState(() {
      if (item.isLiked) {
        item.isLiked = false;
        item.likesCount = (item.likesCount - 1).clamp(0, 999999);
      } else {
        item.isLiked = true;
        item.likesCount++;
      }
    });
    if (!_live || item.id.startsWith('tmp_')) return;
    try {
      final res = await Api.toggleCommentLike(item.id);
      if (!mounted) return;
      setState(() {
        if (res['liked'] is bool) item.isLiked = res['liked'] as bool;
        if (res['likesCount'] is num) item.likesCount = (res['likesCount'] as num).toInt();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        item.isLiked = wasLiked;
        item.likesCount = prevCount;
      });
      showApiError(e);
    }
  }

  Future<void> _confirmDelete(CommentItem item) async {
    if (!_live || item.userId.isEmpty || item.userId != _myId || item.id.startsWith('tmp_')) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Delete comment?', style: TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await Api.deleteComment(item.id);
      if (!mounted) return;
      setState(() {
        _comments.remove(item);
        for (final c in _comments) {
          c.replies.remove(item);
        }
      });
      _notifyCount();
    } catch (e) {
      if (!mounted) return;
      showApiError(e);
    }
  }

  void _toggleShowReplies(CommentItem item) {
    setState(() {
      item.showReplies = !item.showReplies;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentController.removeListener(_onTextChanged);
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF121212), // Authentic Instagram dark background
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
      child: SizedBox(
        height: Get.height * 0.85,
        child: Column(
          children: [
          // Drag Handle & Top Header
          Column(
            children: [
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
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: "Comments"),
                  Tab(text: "Likes"),
                ],
              ),
              Divider(color: Colors.white.withOpacity(0.12), height: 1),
            ],
          ),

          // Content List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Comments Tab
                _loadingComments
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : _comments.isEmpty
                        ? Center(
                            child: Text(
                              "No comments yet",
                              style: TextStyle(color: Colors.grey[500], fontSize: 13),
                            ),
                          )
                        : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _comments.length,
                  itemBuilder: (context, index) {
                    return _buildCommentTile(_comments[index]);
                  },
                ),
                // Likes Tab
                _loadingLikes
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _likes.length,
                  itemBuilder: (context, index) {
                    final like = _likes[index];
                    final isFollowing = like['isFollowing'] as bool;
                    return ListTile(
                      onTap: () {
                        openUserProfile(userId: _str(like['id']), username: _str(like['username']));
                      },
                      leading: UserAvatar(
                        radius: 20,
                        src: _str(like['userAvatar']),
                        name: _str(like['name']).isNotEmpty ? _str(like['name']) : _str(like['username']),
                      ),
                      title: Text(like['username'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text(like['name'], style: TextStyle(color: Colors.grey[400])),
                      trailing: like['isSelf'] == true ? null : SizedBox(
                        height: 32,
                        width: 95,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isFollowing ? const Color(0xFF363636) : const Color(0xFF0095F6),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _toggleFollowLike(like),
                          child: Text(
                            isFollowing ? "Following" : "Follow",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          if (_tabController.index == 0) ...[
            // Replying to banner
            if (_replyingToUsername != null)
              Container(
                color: const Color(0xFF262626),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      "Replying to ",
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                    Text(
                      "@$_replyingToUsername",
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _cancelReply,
                      child: Icon(Icons.close, size: 16, color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),

            // Quick Emoji Bar (Instagram Style)
            Container(
              color: const Color(0xFF1E1E1E),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _quickEmojis.map((emoji) {
                    return TapScale(
                      onTap: () => _insertEmoji(emoji),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            Divider(color: Colors.white.withOpacity(0.1), height: 1),

            // Bottom Input Field (Instagram Style)
            Container(
              padding: EdgeInsets.only(
                left: 14,
                right: 14,
                top: 10,
                bottom: MediaQuery.of(context).viewInsets.bottom + 12,
              ),
              color: const Color(0xFF121212),
              child: Row(
                children: [
                  UserAvatar(
                    radius: 18,
                    src: _myAvatar,
                    name: _myUsername,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      focusNode: _commentFocusNode,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      maxLines: 4,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: _replyingToUsername != null
                            ? "Reply to @$_replyingToUsername..."
                            : (widget.postOwnerUsername != null
                                ? "Add a comment for ${widget.postOwnerUsername}..."
                                : "Add a comment..."),
                        hintStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TapScale(
                    onTap: _isTyping ? _addComment : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: Text(
                        "Post",
                        style: TextStyle(
                          color: _isTyping ? const Color(0xFF0095F6) : const Color(0xFF0095F6).withOpacity(0.4),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ));
  }

  Widget _buildCommentTile(CommentItem comment, {bool isReply = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: () => _confirmDelete(comment),
      child: Padding(
      padding: EdgeInsets.only(
        top: 12,
        bottom: 12,
        left: isReply ? 42 : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              GestureDetector(
                onTap: () => openUserProfile(userId: comment.userId, username: comment.username),
                child: UserAvatar(
                  radius: isReply ? 14 : 18,
                  src: comment.userAvatar,
                  name: comment.username,
                ),
              ),
              const SizedBox(width: 12),

              // Comment Content Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Username + Text
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: comment.username,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: isReply ? 12 : 13,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => openUserProfile(userId: comment.userId, username: comment.username),
                          ),
                          if (comment.isVerified) ...[
                            const WidgetSpan(
                              child: Padding(
                                padding: EdgeInsets.only(left: 4, right: 2),
                                child: Icon(Icons.verified, color: Color(0xFF0095F6), size: 12),
                              ),
                            ),
                          ],
                          const TextSpan(text: "  "),
                          TextSpan(
                            text: comment.text,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: isReply ? 12 : 13,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Action Row: Time • Likes • Reply
                    Row(
                      children: [
                        Text(
                          comment.timeAgo,
                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                        ),
                        if (comment.likesCount > 0) ...[
                          const SizedBox(width: 12),
                          Text(
                            "${comment.likesCount} ${comment.likesCount == 1 ? 'like' : 'likes'}",
                            style: TextStyle(color: Colors.grey[500], fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: () => _startReply(comment.username, isReply ? (comment.parentId ?? _replyingToCommentId ?? comment.id) : comment.id),
                          child: Text(
                            "Reply",
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              GestureDetector(
                onTap: () => _toggleLike(comment),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Icon(
                    comment.isLiked ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: comment.isLiked ? Colors.red : Colors.grey[500],
                  ),
                ),
              ),
            ],
          ),

          // Render Expandable Replies
          if (comment.replies.isNotEmpty && !isReply) ...[
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 8),
              child: GestureDetector(
                onTap: () => _toggleShowReplies(comment),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 1,
                      color: Colors.grey[700],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.showReplies
                          ? "Hide replies"
                          : "View ${comment.replies.length} ${comment.replies.length == 1 ? 'reply' : 'replies'}",
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (comment.showReplies)
              Column(
                children: comment.replies.map((reply) => _buildCommentTile(reply, isReply: true)).toList(),
              ),
          ],
        ],
      ),
      ),
    );
  }
}

