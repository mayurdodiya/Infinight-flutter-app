import 'package:flutter/foundation.dart';

/// "My profile data changed" signal. Call [ProfileRefresh.bump] after something that changes what the
/// own Profile tab shows (new post, deleted post, edited caption); the Profile tab listens and reloads.
class ProfileRefresh {
  ProfileRefresh._();
  static final ValueNotifier<int> version = ValueNotifier<int>(0);
  static void bump() => version.value++;
}
