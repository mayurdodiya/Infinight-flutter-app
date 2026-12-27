import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Services/session.dart';

/// Remembers (on this phone, per signed-in user) which individual stories were already viewed.
/// A person only counts as "seen" (and moves to the end of the row) when ALL of their stories are seen.
class SeenStories {
  SeenStories._();

  /// Bumps whenever the seen list changes so the stories row can rebuild.
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static const int _maxKept = 400; // stories live 24h, so old ids are useless
  static final List<String> _ids = []; // oldest first
  static final Set<String> _set = {};
  static String? _loadedFor;

  static String get _key {
    final u = Session.user;
    final id = (u?['id'] ?? u?['_id'] ?? u?['username'] ?? 'guest').toString();
    return 'seen_story_ids_$id';
  }

  static Future<void> load() async {
    final key = _key;
    if (_loadedFor == key) return;
    _ids.clear();
    _set.clear();
    try {
      final raw = (await SharedPreferences.getInstance()).getString(key);
      if (raw != null) {
        for (final v in (jsonDecode(raw) as List)) {
          _ids.add(v.toString());
          _set.add(v.toString());
        }
      }
    } catch (_) {}
    _loadedFor = key;
    version.value++;
  }

  static bool isStorySeen(String storyId) => _set.contains(storyId);

  /// True only when the person has stories and every one of them was viewed.
  static bool allSeen(Iterable<String> storyIds) {
    final list = storyIds.toList();
    return list.isNotEmpty && list.every(_set.contains);
  }

  static Future<void> markStorySeen(String storyId) async {
    if (storyId.isEmpty) return;
    await load();
    if (!_set.add(storyId)) return;
    _ids.add(storyId);
    if (_ids.length > _maxKept) {
      final drop = _ids.removeAt(0);
      _set.remove(drop);
    }
    version.value++;
    try {
      (await SharedPreferences.getInstance()).setString(_key, jsonEncode(_ids));
    } catch (_) {}
  }
}

/// Remembers (on this phone, per signed-in user) which feed posts were already shown,
/// so a refresh can put fresh posts first and shuffle the ones the user has already seen.
class SeenPosts {
  SeenPosts._();

  static const int _maxKept = 600;
  static final List<String> _ids = []; // oldest first
  static final Set<String> _set = {};
  static String? _loadedFor;
  static Timer? _saveTimer;

  static String get _key {
    final u = Session.user;
    final id = (u?['id'] ?? u?['_id'] ?? u?['username'] ?? 'guest').toString();
    return 'seen_post_ids_$id';
  }

  static Future<void> load() async {
    final key = _key;
    if (_loadedFor == key) return;
    _ids.clear();
    _set.clear();
    try {
      final raw = (await SharedPreferences.getInstance()).getString(key);
      if (raw != null) {
        for (final v in (jsonDecode(raw) as List)) {
          _ids.add(v.toString());
          _set.add(v.toString());
        }
      }
    } catch (_) {}
    _loadedFor = key;
  }

  static bool isSeen(String postId) => _set.contains(postId);

  /// Called when a post card is shown. Cheap: the disk write is batched.
  static void mark(String postId) {
    if (postId.isEmpty || !_set.add(postId)) return;
    _ids.add(postId);
    if (_ids.length > _maxKept) _set.remove(_ids.removeAt(0));
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), () async {
      try {
        (await SharedPreferences.getInstance()).setString(_key, jsonEncode(_ids));
      } catch (_) {}
    });
  }
}
