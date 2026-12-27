import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/profile_page.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/api_client.dart';
import 'package:login/Services/session.dart';
import 'package:login/SocialScreens/new_story_page.dart';
import 'package:login/SocialScreens/user_story_page.dart';
import 'package:login/Utils/seen_stories.dart';
import 'package:login/Utils/profile_refresh.dart';
import 'package:login/SocialScreens/user_profile_data.dart';

/// Small helpers shared by the social screens (feed, comments, likes, stories).

String apiErrorMessage(Object e) => e is ApiException ? e.message : e.toString();

void showApiError(Object e, [String title = 'Something went wrong']) {
  Get.snackbar(
    title,
    apiErrorMessage(e),
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.black87,
    colorText: Colors.white,
    margin: const EdgeInsets.all(10),
  );
}

/// Bottom sheet to edit a post's caption. Saves it on the server and returns the new caption,
/// or null when the user cancelled or saving failed (an error message is shown in that case).
Future<String?> editPostCaption(String postId, String current) async {
  final controller = TextEditingController(text: current);
  var busy = false;
  final result = await Get.bottomSheet<String>(
    StatefulBuilder(
      builder: (context, setSheet) => PopScope(
        canPop: !busy,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                    const SizedBox(height: 16),
                    const Text('Edit post', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('You can change the caption. The photos and videos stay the same.',
                        style: TextStyle(color: Colors.white54, fontSize: 12.5)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      enabled: !busy,
                      autofocus: true,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 2200,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Write a caption…',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.45)),
                        counterStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.08),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: busy ? null : () => Get.back(),
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(color: Colors.white.withOpacity(busy ? 0.05 : 0.1), borderRadius: BorderRadius.circular(23)),
                              alignment: Alignment.center,
                              child: Text('Cancel', style: TextStyle(color: busy ? Colors.white38 : Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: busy
                                ? null
                                : () async {
                                    final text = controller.text.trim();
                                    if (text == current.trim()) {
                                      Get.back(); // nothing changed
                                      return;
                                    }
                                    setSheet(() => busy = true);
                                    try {
                                      await Api.updatePost(postId, description: text);
                                      Get.back(result: text);
                                    } catch (e) {
                                      setSheet(() => busy = false);
                                      showApiError(e, 'Could not update post');
                                    }
                                  },
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(color: const Color(0xFF0095F6).withOpacity(busy ? 0.7 : 1), borderRadius: BorderRadius.circular(23)),
                              alignment: Alignment.center,
                              child: busy
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                                  : const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
    ),
    isScrollControlled: true,
    isDismissible: true,
  );
  controller.dispose();
  if (result != null) {
    ProfileRefresh.bump();
    Get.snackbar('Post updated', 'Your caption has been saved.',
        snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white, margin: const EdgeInsets.all(10));
  }
  return result;
}

bool _openingMyStatus = false;

/// Opens the signed-in user's own status (story viewer). With no live status it opens the add-status screen.
Future<void> openMyStatus() async {
  if (_openingMyStatus) return; // ignore double taps while loading
  _openingMyStatus = true;
  try {
    final groups = await Api.stories();
    Map<String, dynamic>? mine;
    for (final g in groups) {
      if (g['isMine'] == true && (g['stories'] as List? ?? const []).isNotEmpty) {
        mine = Map<String, dynamic>.from(g);
        break;
      }
    }
    if (mine == null) {
      await Get.to(() => const NewStoryPage(), transition: Transition.downToUp, duration: const Duration(milliseconds: 320));
      return;
    }
    final me = Session.user ?? const <String, dynamic>{};
    final model = await fetchUserProfileModel(
      userId: (me['id'] ?? me['_id'] ?? '').toString(),
      username: (me['username'] ?? '').toString(),
    );
    if (model == null) return;
    await SeenStories.load();
    final items = <StoryItem>[];
    for (final s in (mine['stories'] as List)) {
      if (s is Map && s['type'] != 'video' && (s['url'] ?? '').toString().isNotEmpty) {
        items.add(StoryItem((s['id'] ?? '').toString(), s['url'].toString()));
      }
    }
    if (items.isEmpty) return;
    final firstUnseen = items.indexWhere((e) => !SeenStories.isStorySeen(e.id));
    await Get.to(
      () => UserStoryPage(authorProfile: model, storyItems: items, initialStoryIndex: firstUnseen < 0 ? 0 : firstUnseen),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  } catch (e) {
    showApiError(e, 'Could not open your status');
  } finally {
    _openingMyStatus = false;
  }
}

/// True when the post belongs to the signed-in user (only they can delete it).
bool isMyPost({String? authorId, String? username}) {
  final u = Session.user;
  if (u == null || !Session.isLoggedIn) return false;
  final myId = (u['id'] ?? u['_id'] ?? '').toString();
  if (authorId != null && authorId.isNotEmpty && myId.isNotEmpty) return authorId == myId;
  final myName = (u['username'] ?? '').toString();
  return username != null && username.isNotEmpty && myName.isNotEmpty && username == myName;
}

/// Asks "Delete this post?" in a bottom sheet and, on confirm, deletes it on the server.
/// Returns true only when the post was really deleted. Stays open with a message if it fails.
Future<bool> confirmAndDeletePost(String postId) => _confirmDeleteSheet(
      title: 'Delete this post?',
      body: 'It will be removed from your profile and the feed, along with its likes and comments. This cannot be undone.',
      doneTitle: 'Post deleted',
      doneBody: 'Your post has been removed.',
      errorTitle: 'Could not delete post',
      run: () => Api.deletePost(postId),
    );

/// Same confirmation for a story (status).
Future<bool> confirmAndDeleteStory(String storyId) => _confirmDeleteSheet(
      title: 'Delete this status?',
      body: 'It will be removed for everyone who can see it. This cannot be undone.',
      doneTitle: 'Status deleted',
      doneBody: 'Your status has been removed.',
      errorTitle: 'Could not delete status',
      run: () => Api.deleteStory(storyId),
    );

Future<bool> _confirmDeleteSheet({
  required String title,
  required String body,
  required String doneTitle,
  required String doneBody,
  required String errorTitle,
  required Future<dynamic> Function() run,
}) async {
  var busy = false;
  final ok = await Get.bottomSheet<bool>(
    StatefulBuilder(
      builder: (context, setSheet) => PopScope(
        canPop: !busy,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: const Color(0xFFE53935).withOpacity(0.15), shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE53935), size: 28),
                  ),
                  const SizedBox(height: 16),
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.35),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: busy ? null : () => Get.back(result: false),
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(color: Colors.white.withOpacity(busy ? 0.05 : 0.1), borderRadius: BorderRadius.circular(23)),
                            alignment: Alignment.center,
                            child: Text('Cancel', style: TextStyle(color: busy ? Colors.white38 : Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: busy
                              ? null
                              : () async {
                                  setSheet(() => busy = true);
                                  try {
                                    await run();
                                    Get.back(result: true);
                                  } catch (e) {
                                    setSheet(() => busy = false);
                                    showApiError(e, errorTitle);
                                  }
                                },
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(color: const Color(0xFFE53935).withOpacity(busy ? 0.6 : 1), borderRadius: BorderRadius.circular(23)),
                            alignment: Alignment.center,
                            child: busy
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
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
    isDismissible: true,
    enableDrag: true,
  );
  if (ok == true) {
    if (doneTitle == 'Post deleted') ProfileRefresh.bump();
    Get.snackbar(doneTitle, doneBody,
        snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white, margin: const EdgeInsets.all(10));
  }
  return ok == true;
}

/// Loads a public profile (by id when known, otherwise by username).
Future<UserProfileModel?> fetchUserProfileModel({String? userId, String? username}) async {
  try {
    Map<String, dynamic> data;
    if (userId != null && userId.isNotEmpty) {
      data = await Api.publicProfile(userId);
    } else if (username != null && username.isNotEmpty) {
      data = await Api.profileByUsername(username);
    } else {
      return null;
    }
    if (data.isEmpty) return null;
    return userProfileFromJson(data);
  } catch (e) {
    showApiError(e);
    return null;
  }
}

/// Resolves a username to the backend user id (null when it can't be found).
Future<String?> resolveUserId(String username) async {
  try {
    final data = await Api.profileByUsername(username);
    final id = data['id'];
    return id == null ? null : id.toString();
  } catch (_) {
    return null;
  }
}

/// Opens another member's profile exactly like the old `getUserProfile(...)` navigation did.
Future<void> openUserProfile({String? userId, String? username}) async {
  final model = await fetchUserProfileModel(userId: userId, username: username);
  if (model == null) return;
  Get.to(
    () => ProfilePage(
      userProfile: model,
      isCurrentUser: false,
      showBackButton: true,
    ),
    transition: Transition.rightToLeftWithFade,
  );
}
