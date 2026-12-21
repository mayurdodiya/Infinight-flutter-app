import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/profile_page.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/api_client.dart';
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
