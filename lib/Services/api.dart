import 'api_client.dart';
import 'session.dart';

typedef Json = Map<String, dynamic>;

/// Every backend endpoint the app uses, one static method each.
/// Methods return the decoded JSON envelope (`{success, data, ...}`) unless
/// noted. List helpers return `List<Json>` straight from `data`.
/// All media URLs coming back are already absolute.
class Api {
  Api._();

  static final ApiClient _c = ApiClient.instance;

  static List<Json> _list(Json res, [String key = 'data']) {
    final v = res[key];
    if (v is List) return v.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    return <Json>[];
  }

  static Json _obj(Json res, [String key = 'data']) {
    final v = res[key];
    return v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
  }

  // ------------------------------------------------------------------ auth
  /// Login step 1. Throws [ApiException] with code `USER_NOT_FOUND` for unknown numbers.
  static Future<Json> sendOtp(String countryCode, String phone) =>
      _c.post('/auth/send-otp', body: {'countryCode': countryCode, 'phone': phone});

  /// Registration step 1: creates the pending account and sends the OTP.
  static Future<Json> register({
    required String countryCode,
    required String phone,
    required String name,
    required String email,
    required String dob,
  }) =>
      _c.post('/auth/register', body: {
        'countryCode': countryCode,
        'phone': phone,
        'name': name,
        'email': email,
        'dob': dob,
      });

  /// Step 2 (login + register). Stores the token in [Session]. Any OTP is accepted for now.
  /// Returns the envelope: `{token, user, isNewUser}`.
  static Future<Json> verifyOtp(String countryCode, String phone, String otp) async {
    final res = await _c.post('/auth/verify-otp', body: {'countryCode': countryCode, 'phone': phone, 'otp': otp});
    await Session.save(res['token'] as String, _obj(res, 'user'));
    return res;
  }

  /// Permanently deletes the signed-in account (DELETE /user/profile), then signs out locally.
  static Future<void> deleteAccount() async {
    await _c.delete('/user/profile');
    await Session.clear();
  }

  static Future<void> logout() async {
    try {
      await _c.post('/auth/logout');
    } catch (_) {
      // best effort — local sign-out always happens
    }
    await Session.clear();
  }

  // --------------------------------------------------------------- profile
  /// Own profile in `UserProfileModel` shape + account fields (email, dob, occupation...).
  static Future<Json> profile() async {
    final res = await _c.get('/user/profile');
    final data = _obj(res);
    await Session.updateUser(data);
    return data;
  }

  /// Fields: name, email, dob, username, avatar, bio, occupation, companyName, jobRole,
  /// designation, annualIncome, interests (List<String>), favouriteDj ...
  static Future<Json> updateProfile(Json fields) async {
    final res = await _c.put('/user/profile', body: fields);
    final data = _obj(res);
    await Session.updateUser(data);
    return data;
  }

  static Future<Json> publicProfile(String userId) async => _obj(await _c.get('/user/$userId/profile'));
  static Future<Json> profileByUsername(String username) async => _obj(await _c.get('/user/by-username/$username'));

  /// Returns `{following: bool, followersCount: int, followersLabel: String}`.
  static Future<Json> toggleFollow(String userId) => _c.post('/user/$userId/follow');

  static Future<List<Json>> followers(String userId) async => _list(await _c.get('/user/$userId/followers'));
  static Future<List<Json>> following(String userId) async => _list(await _c.get('/user/$userId/following'));
  static Future<List<Json>> searchUsers(String q) async => _list(await _c.get('/user/search', query: {'q': q}));

  // ---------------------------------------------------------------- venues
  /// `sort`: trending | rating | price | distance | newest. Pass lat/lng for real distances.
  static Future<List<Json>> venues({
    String? category,
    String? search,
    String? sort,
    bool featured = false,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 50,
  }) async =>
      _list(await _c.get('/venue', query: {
        'category': category,
        'search': search,
        'sort': sort,
        'featured': featured ? 'true' : null,
        'lat': lat,
        'lng': lng,
        'page': page,
        'limit': limit,
      }));

  static Future<List<Json>> featuredVenues() async => _list(await _c.get('/venue/featured'));

  /// Venue + `events` (upcoming events at this venue).
  static Future<Json> venue(String id, {double? lat, double? lng}) async =>
      _obj(await _c.get('/venue/$id', query: {'lat': lat, 'lng': lng}));

  // ---------------------------------------------------------------- events
  static Future<List<Json>> events({String? search, String? venueId, bool upcoming = true, int page = 1, int limit = 50}) async =>
      _list(await _c.get('/event', query: {
        'search': search,
        'venueId': venueId,
        'upcoming': upcoming ? null : 'false',
        'page': page,
        'limit': limit,
      }));

  static Future<Json> event(String id) async => _obj(await _c.get('/event/$id'));

  // ---------------------------------------------------------------- offers
  /// Hero banners for the Home carousel.
  static Future<List<Json>> offers() async => _list(await _c.get('/offer'));

  /// Corporate / Group / Birthday cards on the venue Offers screen.
  static Future<List<Json>> offerPackages({String? venueId}) async =>
      _list(await _c.get('/offer/packages', query: {'venueId': venueId}));

  /// The booking/enquiry form: name, guests, date, contact, requirements, offerType, venueId.
  static Future<Json> submitEnquiry(Json form) => _c.post('/offer/enquiry', body: form);

  // --------------------------------------------------------- subscriptions
  static Future<List<Json>> plans() async => _list(await _c.get('/subscription'));

  /// `{data: [...all], active: {...planName, endsAt...} | null}`
  static Future<Json> mySubscriptions() => _c.get('/user/my-subscriptions');

  /// Returns `{paymentId, orderId, amount, ...}` (payments are simulated for now).
  static Future<Json> createOrder(String planId) async => _obj(await _c.post('/payment/create-order', body: {'subscriptionId': planId}));

  static Future<Json> verifyPayment(String paymentId, {String orderId = '', String razorpayPaymentId = '', String signature = ''}) =>
      _c.post('/payment/verify', body: {
        'paymentId': paymentId,
        'razorpayOrderId': orderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': signature,
      });

  /// Convenience: create order + verify in one call (stub gateway). Returns the verify envelope.
  static Future<Json> purchasePlan(String planId) async {
    final order = await createOrder(planId);
    return verifyPayment(order['paymentId'] as String, orderId: (order['orderId'] ?? '') as String);
  }

  // -------------------------------------------------------------- wishlist
  /// `{venues: [...], events: [...]}`
  static Future<Json> wishlist({String? type}) => _c.get('/wishlist', query: {'type': type});

  /// type = 'venue' | 'event' | 'post'. Returns `{wishlisted: bool}`.
  /// With [saved] the server sets that exact state (safe for double taps); without it the call flips it as before.
  static Future<Json> toggleWishlist(String type, String id, {bool? saved}) =>
      _c.post('/wishlist/toggle', body: {'type': type, 'id': id, if (saved != null) 'wishlisted': saved});

  // --------------------------------------------------------- notifications
  /// Envelope with `data` list and `unreadCount`.
  static Future<Json> notifications({int page = 1, int limit = 50}) => _c.get('/notification', query: {'page': page, 'limit': limit});
  static Future<Json> markNotificationRead(String id) => _c.put('/notification/$id/read');
  static Future<Json> markAllNotificationsRead() => _c.put('/notification/read-all');

  // ---------------------------------------------------------------- social
  static Future<Json> feed({int page = 1, int limit = 20, bool followingOnly = false}) =>
      _c.get('/social-feed', query: {'page': page, 'limit': limit, 'following': followingOnly ? 'true' : null});

  static Future<Json> myPosts({int page = 1, int limit = 30}) => _c.get('/social-feed/my-posts', query: {'page': page, 'limit': limit});
  static Future<Json> userPosts(String userId, {int page = 1, int limit = 30}) => _c.get('/social-feed/user/$userId', query: {'page': page, 'limit': limit});

  /// media: `[{type: 'image'|'video', url}]` (upload first with [uploadMedia]).
  static Future<Json> createPost({String description = '', String captionHighlight = '', List<Json> media = const [], String? venueId}) async =>
      _obj(await _c.post('/social-feed', body: {
        'description': description,
        'captionHighlight': captionHighlight,
        'media': media,
        if (venueId != null) 'venueId': venueId,
      }));

  static Future<Json> deletePost(String postId) => _c.delete('/social-feed/$postId');

  /// Edits the caption of one of your own posts. Returns the updated post.
  static Future<Json> updatePost(String postId, {required String description}) async =>
      _obj(await _c.put('/social-feed/$postId', body: {'description': description}));

  // ---------------------------------------------------------------- stories (24h status)
  /// Everyone's live stories grouped by person (own group first): `[{user, stories:[{id,url,type,createdAt}], latestAt, isMine}]`.
  static Future<List<Json>> stories() async => _list(await _c.get('/stories'));

  /// Adds a story from an already uploaded file (see [uploadMedia]).
  static Future<Json> createStory(String url, {String type = 'image', String caption = ''}) async =>
      _obj(await _c.post('/stories', body: {'url': url, 'type': type, 'caption': caption}));

  static Future<Json> deleteStory(String id) => _c.delete('/stories/$id');

  /// Returns `{liked: bool, likesCount: int}`.
  /// With [like] the server sets that exact state (safe for double taps / stale screens);
  /// without it the call is a plain toggle.
  static Future<Json> toggleLike(String postId, {bool? like}) =>
      _c.post('/social-feed/$postId/like', body: like == null ? null : {'liked': like});
  static Future<List<Json>> likes(String postId) async => _list(await _c.get('/social-feed/$postId/likes'));

  static Future<Json> addComment(String postId, String text, {String? parentId}) async =>
      _obj(await _c.post('/social-feed/$postId/comment', body: {'description': text, if (parentId != null) 'parentId': parentId}));

  /// Top-level comments (newest first) each with a `replies` list.
  static Future<List<Json>> comments(String postId) async => _list(await _c.get('/social-feed/$postId/comments'));

  /// Returns `{liked: bool, likesCount: int}`.
  static Future<Json> toggleCommentLike(String commentId) => _c.post('/social-feed/comment/$commentId/like');
  static Future<Json> deleteComment(String commentId) => _c.delete('/social-feed/comment/$commentId');

  // ---------------------------------------------------------------- upload
  /// Uploads an image/video from a local path and returns its absolute URL.
  static Future<String> uploadMedia(String filePath) async {
    final res = await _c.upload('/upload/media', filePath);
    return res['url'] as String;
  }

  // ---------------------------------------------------------------- config
  /// `{tickerMessages, venueCategories, interests, benefits, planBenefits, ...}` (no login needed).
  static Future<Json> appConfig() async => _obj(await _c.get('/app/config'));
}
