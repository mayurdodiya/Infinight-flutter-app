import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'motion.dart';
import '../HomeScreens/profile_page.dart';
import '../SocialScreens/user_profile_data.dart';
class CommentItem {
  final String id;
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

class CommentBottomSheet extends StatefulWidget {
  final String? postOwnerUsername;
  final String? commentsCount;

  const CommentBottomSheet({
    super.key,
    this.postOwnerUsername,
    this.commentsCount,
  });

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  late TabController _tabController;
  
  bool _isTyping = false;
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
    _comments = [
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

  void _addComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final newComment = CommentItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: "you",
      userAvatar: "assets/explore/club5.jpg",
      text: text,
      timeAgo: "Just now",
      isVerified: false,
      likesCount: 0,
      isLiked: false,
    );

    setState(() {
      if (_replyingToCommentId != null) {
        // Find targeted parent comment
        for (var c in _comments) {
          if (c.id == _replyingToCommentId) {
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
  }

  void _toggleLike(CommentItem item) {
    setState(() {
      if (item.isLiked) {
        item.isLiked = false;
        item.likesCount = (item.likesCount - 1).clamp(0, 999999);
      } else {
        item.isLiked = true;
        item.likesCount++;
      }
    });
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
                ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _comments.length,
                  itemBuilder: (context, index) {
                    return _buildCommentTile(_comments[index]);
                  },
                ),
                // Likes Tab
                ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _likes.length,
                  itemBuilder: (context, index) {
                    final like = _likes[index];
                    final isFollowing = like['isFollowing'] as bool;
                    return ListTile(
                      onTap: () {
                        Get.to(
                          () => ProfilePage(
                            userProfile: getUserProfile(like['username']),
                            isCurrentUser: false,
                            showBackButton: true,
                          ),
                          transition: Transition.rightToLeftWithFade,
                        );
                      },
                      leading: CircleAvatar(
                        backgroundImage: AssetImage(like['userAvatar']),
                      ),
                      title: Text(like['username'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text(like['name'], style: TextStyle(color: Colors.grey[400])),
                      trailing: SizedBox(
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
                          onPressed: () {
                            setState(() {
                              like['isFollowing'] = !isFollowing;
                            });
                          },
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
                  const CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage("assets/explore/club5.jpg"),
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
    return Padding(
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
                onTap: () {
                  Get.to(
                    () => ProfilePage(
                      userProfile: getUserProfile(comment.username),
                      isCurrentUser: false,
                      showBackButton: true,
                    ),
                    transition: Transition.rightToLeftWithFade,
                  );
                },
                child: CircleAvatar(
                  radius: isReply ? 14 : 18,
                  backgroundImage: AssetImage(comment.userAvatar),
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
                              ..onTap = () {
                                Get.to(
                                  () => ProfilePage(
                                    userProfile: getUserProfile(comment.username),
                                    isCurrentUser: false,
                                    showBackButton: true,
                                  ),
                                  transition: Transition.rightToLeftWithFade,
                                );
                              },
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
                          onTap: () => _startReply(comment.username, isReply ? _replyingToCommentId ?? comment.id : comment.id),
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
    );
  }
}

