import 'package:get/get.dart';

class UserProfileModel {
  final String username;
  final String fullName;
  final String userType;
  final String userAvatar;
  final String category;
  final String bio;
  final String website;
  final String postsCount;
  final String followersCount;
  final int rawFollowersCount;
  final String followingCount;
  final List<String> mutualFollowers;
  final List<HighlightModel> highlights;
  final List<PostGridItem> posts;
  final List<ReelItem> reels;
  final List<Map<String, String>> savedVenues;
  final List<Map<String, String>> savedEvents;

  // Optional, default-backed — existing callers (Social feed, other
  // profiles) are unaffected; only the redesigned Profile tab reads these.
  final String nightsCount;
  final String monthlyNights;
  final String tier;
  final String monthlyVenues;
  final String favouriteDj;
  final List<double> weeklyActivity;
  final String userId;
  final bool isFollowing;

  /// Banner photo URL; empty = the app's default banner.
  final String coverImage;

  UserProfileModel({
    required this.username,
    required this.fullName,
    required this.userType,
    required this.userAvatar,
    required this.category,
    required this.bio,
    required this.website,
    required this.postsCount,
    required this.followersCount,
    required this.rawFollowersCount,
    required this.followingCount,
    required this.mutualFollowers,
    required this.highlights,
    required this.posts,
    required this.reels,
    required this.savedVenues,
    this.savedEvents = const [],
    this.nightsCount = '0',
    this.monthlyNights = '0',
    this.tier = 'Member',
    this.monthlyVenues = '0',
    this.favouriteDj = '',
    this.weeklyActivity = const [0.3, 0.5, 0.4, 0.7, 0.6, 0.9, 1.0],
    this.userId = '',
    this.isFollowing = false,
    this.coverImage = '',
  });
}

class HighlightModel {
  final String title;
  final String coverImage;
  final List<String> storyImages;

  HighlightModel({
    required this.title,
    required this.coverImage,
    required this.storyImages,
  });
}

class PostGridItem {
  final String id;
  final List<Map<String, dynamic>> mediaList;
  final String captionHighlight;
  final String caption;
  final int likes;
  final String comments;
  final String timeAgo;
  final bool isVideo;
  final bool isCarousel;
  final String? videoThumbnail;

  /// Whether the signed-in user has already liked this post (from the profile payload).
  final bool likedByMe;

  PostGridItem({
    required this.id,
    required this.mediaList,
    required this.captionHighlight,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.timeAgo,
    this.isVideo = false,
    this.isCarousel = false,
    this.videoThumbnail,
    this.likedByMe = false,
  });

  bool get hasVideo =>
      isVideo || mediaList.any((m) => m["type"] == "video" || m["url"].toString().endsWith(".mp4"));

  String? get firstVideoUrl {
    final match = mediaList.firstWhere(
      (m) => m["type"] == "video" || m["url"].toString().endsWith(".mp4"),
      orElse: () => <String, dynamic>{},
    );
    return match["url"];
  }

  String get thumbnail {
    if (videoThumbnail != null && videoThumbnail!.isNotEmpty) {
      return videoThumbnail!;
    }
    if (mediaList.isNotEmpty) {
      final first = mediaList.first;
      return first["url"] ?? "assets/post/posts1.jpg";
    }
    return "assets/post/posts1.jpg";
  }
}

class ReelItem {
  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final String views;
  final String caption;
  final int likes;
  final String musicTitle;

  ReelItem({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.views,
    required this.caption,
    required this.likes,
    required this.musicTitle,
  });
}

// Global dataset of user profiles
final Map<String, UserProfileModel> mockUserProfiles = {
  "advaith.srivatsa": UserProfileModel(
    username: "advaith.srivatsa",
    fullName: "Advaith Srivatsa",
    userType: "Gold Member 🏆",
    userAvatar: "assets/home/advaith.jpg",
    category: "VIP Explorer • Tech & Nightlife",
    bio: "🚀 Tech Entrepreneur & Nightlife Connoisseur\n🍸 Resident Member @ Kitty Su, Dragonfly & AER\n📍 Mumbai, Maharashtra\n📩 VIP reservations & bookings",
    website: "advaith.srivatsa.vip/access",
    postsCount: "24",
    followersCount: "38.5K",
    rawFollowersCount: 38500,
    followingCount: "450",
    mutualFollowers: ["aarav.mehta", "isha.kapoor", "vikram.s"],
    nightsCount: "87",
    monthlyNights: "9",
    tier: "Black Diamond",
    monthlyVenues: "4",
    favouriteDj: "Kyra",
    weeklyActivity: [0.35, 0.55, 0.4, 0.7, 0.6, 0.95, 1.0],
    highlights: [
      HighlightModel(
        title: "Parties 🍾",
        coverImage: "assets/explore/club1.jpg",
        storyImages: ["assets/explore/club1.jpg", "assets/feed/new_feed1.jpg"],
      ),
      HighlightModel(
        title: "Venues 🍸",
        coverImage: "assets/explore/club3.jpg",
        storyImages: ["assets/explore/club3.jpg", "assets/explore/club5.jpg"],
      ),
      HighlightModel(
        title: "VIP Nights ✨",
        coverImage: "assets/explore/club6.jpg",
        storyImages: ["assets/explore/club6.jpg", "assets/post/posts2.jpg"],
      ),
      HighlightModel(
        title: "Beats 🎧",
        coverImage: "assets/explore/club8.jpg",
        storyImages: ["assets/explore/club8.jpg", "assets/explore/club10.jpg"],
      ),
      HighlightModel(
        title: "Memories 📸",
        coverImage: "assets/post/posts4.jpg",
        storyImages: ["assets/post/posts4.jpg", "assets/post/posts5.jpg"],
      ),
      HighlightModel(
        title: "Rooftop 🌇",
        coverImage: "assets/explore/club5.jpg",
        storyImages: ["assets/explore/club5.jpg", "assets/explore/club7.jpg"],
      ),
      HighlightModel(
        title: "Squad 🔥",
        coverImage: "assets/social/social1.jpeg",
        storyImages: ["assets/social/social1.jpeg", "assets/social/social2.jpeg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "p1",
        mediaList: [
          {"type": "image", "url": "assets/post/posts1.jpg"},
          {"type": "image", "url": "assets/post/posts2.jpg"},
        ],
        captionHighlight: "Saturday Night Special",
        caption: "Kitty Su never disappoints. Incredible sound and energy.",
        likes: 1240,
        comments: "84",
        timeAgo: "2 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "p2",
        mediaList: [
          {"type": "video", "url": "assets/intro.mp4"},
        ],
        captionHighlight: "Laser Show Live",
        caption: "When the drops align with the laser beams! 🎛️",
        likes: 3890,
        comments: "156",
        timeAgo: "1 DAY AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "p3",
        mediaList: [
          {"type": "image", "url": "assets/post/posts3.jpg"},
        ],
        captionHighlight: "Golden Hours at AER",
        caption: "Best rooftop skyline in the city. 🌆🍹",
        likes: 2150,
        comments: "92",
        timeAgo: "3 DAYS AGO",
      ),
      PostGridItem(
        id: "p4",
        mediaList: [
          {"type": "image", "url": "assets/post/posts4.jpg"},
          {"type": "image", "url": "assets/explore/club4.jpg"},
        ],
        captionHighlight: "antiSOCIAL underground",
        caption: "Raw bass, zero distractions. The weekend mood.",
        likes: 4500,
        comments: "210",
        timeAgo: "5 DAYS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "p5",
        mediaList: [
          {"type": "image", "url": "assets/post/posts5.jpg"},
        ],
        captionHighlight: "Cocktails & Conversations",
        caption: "Craft concoctions at The Bombay Canteen. 🥂",
        likes: 1820,
        comments: "64",
        timeAgo: "1 WEEK AGO",
      ),
      PostGridItem(
        id: "p6",
        mediaList: [
          {"type": "video", "url": "assets/feed/vidio1.mp4"},
        ],
        captionHighlight: "DJ Set Madness",
        caption: "Turn the bass up! Friday night kickoff. 🎵",
        likes: 5400,
        comments: "312",
        timeAgo: "2 WEEKS AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "p7",
        mediaList: [
          {"type": "image", "url": "assets/profile/profile_post1.jpg"},
        ],
        captionHighlight: "Neon Nights",
        caption: "Green lasers and zero sleep. Worth it. 💚",
        likes: 3120,
        comments: "128",
        timeAgo: "3 WEEKS AGO",
      ),
      PostGridItem(
        id: "p8",
        mediaList: [
          {"type": "image", "url": "assets/profile/profile_post2.jpg"},
        ],
        captionHighlight: "Main Stage Madness",
        caption: "Front row for the closing set. ⚡🙌",
        likes: 2760,
        comments: "96",
        timeAgo: "1 MONTH AGO",
      ),
      PostGridItem(
        id: "p9",
        mediaList: [
          {"type": "image", "url": "assets/profile/profile_post3.jpg"},
        ],
        captionHighlight: "Squad Goals",
        caption: "Same squad, different city, same energy. 🔥",
        likes: 4180,
        comments: "174",
        timeAgo: "1 MONTH AGO",
      ),
      PostGridItem(
        id: "p10",
        mediaList: [
          {"type": "image", "url": "assets/profile/profile_post4.jpg"},
        ],
        captionHighlight: "Peak Weekend",
        caption: "The dancefloor never looked this good. 🎶✨",
        likes: 3540,
        comments: "143",
        timeAgo: "2 MONTHS AGO",
      ),
    ],
    reels: [
      ReelItem(
        id: "r1",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/post/posts1.jpg",
        views: "42.5K",
        caption: "Laser madness at Eclipse ⚡ #Nightlife #Mumbai",
        likes: 3200,
        musicTitle: "Boris Brejcha • Gravity (Club Edit)",
      ),
      ReelItem(
        id: "r2",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/post/posts4.jpg",
        views: "98.2K",
        caption: "Bass drop reaction 🔥 You had to be there!",
        likes: 8900,
        musicTitle: "Tale of Us • Metro",
      ),
      ReelItem(
        id: "r3",
        videoUrl: "assets/home/video1.mp4",
        thumbnailUrl: "assets/explore/club2.jpg",
        views: "18.4K",
        caption: "VIP tables & sparklers 🍾✨",
        likes: 1540,
        musicTitle: "Fisher • Losing It",
      ),
      ReelItem(
        id: "r4",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/explore/club5.jpg",
        views: "64.1K",
        caption: "Midnight frequency in Mumbai 🌃⚡",
        likes: 4720,
        musicTitle: "Artbat • Flame",
      ),
    ],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts1.jpg"},
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts4.jpg"},
      {"name": "Sunburn Union", "location": "Rooftop Bar · Koramangala", "image": "assets/post/posts6.jpg"},
      {"name": "Pangeo", "location": "Global Dining · Brigade Road", "image": "assets/post/posts2.jpg"},
    ],
    savedEvents: [
      {"name": "Sunburn Arena ft. Martin Garrix", "date": "15 Oct 2026", "location": "Mahalaxmi Race Course", "image": "assets/post/posts3.jpg"},
      {"name": "Cavore by Sourberry", "date": "22 Nov 2026", "location": "Field Marshal Cariappa Road", "image": "assets/explore/club2.jpg"},
    ],
  ),

  "aarav.mehta": UserProfileModel(
    username: "aarav.mehta",
    fullName: "Aarav Mehta",
    userType: "Platinum Member 👑",
    userAvatar: "assets/feed/feed1.jpg",
    category: "Sound & Visuals • Nightlife Curator",
    bio: "✨ Beams, haze & late nights at Eclipse\n🎧 Sound Curator | Mumbai • Goa • Dubai\n🍸 Always on the guestlist • No phones after midnight\n📍 Mumbai, India",
    website: "eclipse.vip/members/aarav",
    postsCount: "28",
    followersCount: "14.8K",
    rawFollowersCount: 14800,
    followingCount: "342",
    nightsCount: "52",
    monthlyNights: "6",
    tier: "Gold",
    monthlyVenues: "3",
    favouriteDj: "Nova",
    weeklyActivity: [0.4, 0.3, 0.6, 0.5, 0.8, 0.7, 0.9],
    mutualFollowers: ["isha.kapoor", "vikram.s", "rohan.dj"],
    highlights: [
      HighlightModel(
        title: "Eclipse ⚡",
        coverImage: "assets/feed/new_feed1.jpg",
        storyImages: ["assets/feed/new_feed1.jpg", "assets/explore/club2.jpg"],
      ),
      HighlightModel(
        title: "Venues 🍸",
        coverImage: "assets/explore/club2.jpg",
        storyImages: ["assets/explore/club2.jpg", "assets/explore/club5.jpg"],
      ),
      HighlightModel(
        title: "Beats 🎧",
        coverImage: "assets/explore/club6.jpg",
        storyImages: ["assets/explore/club6.jpg", "assets/post/posts3.jpg"],
      ),
      HighlightModel(
        title: "VIP 🍾",
        coverImage: "assets/explore/club8.jpg",
        storyImages: ["assets/explore/club8.jpg", "assets/post/posts1.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "a1",
        mediaList: [
          {"type": "image", "url": "assets/feed/new_feed1.jpg"},
          {"type": "video", "url": "assets/intro.mp4"},
          {"type": "image", "url": "assets/explore/club2.jpg"},
        ],
        captionHighlight: "Beams and haze",
        caption: "at Eclipse. No phones after midnight.",
        likes: 100000,
        comments: "2M",
        timeAgo: "3 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "a2",
        mediaList: [
          {"type": "image", "url": "assets/explore/club2.jpg"},
        ],
        captionHighlight: "Underground Haven",
        caption: "Raw concrete and heavy subwoofers. Perfect sound design.",
        likes: 14200,
        comments: "480",
        timeAgo: "2 DAYS AGO",
      ),
      PostGridItem(
        id: "a3",
        mediaList: [
          {"type": "video", "url": "assets/intro.mp4"},
        ],
        captionHighlight: "Opening Set",
        caption: "Building the frequency from 122 to 128 BPM. 🎶",
        likes: 29500,
        comments: "1.1K",
        timeAgo: "4 DAYS AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "a4",
        mediaList: [
          {"type": "image", "url": "assets/explore/club5.jpg"},
          {"type": "image", "url": "assets/explore/club7.jpg"},
        ],
        captionHighlight: "Private Booth",
        caption: "Champagne on ice. Surrounded by the best crew.",
        likes: 18900,
        comments: "520",
        timeAgo: "1 WEEK AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "a5",
        mediaList: [
          {"type": "image", "url": "assets/post/posts6.jpg"},
        ],
        captionHighlight: "Night Whispers",
        caption: "When the clock strikes 3 AM in Mumbai.",
        likes: 9800,
        comments: "310",
        timeAgo: "2 WEEKS AGO",
      ),
      PostGridItem(
        id: "a6",
        mediaList: [
          {"type": "image", "url": "assets/explore/club10.jpg"},
        ],
        captionHighlight: "Sanctuary",
        caption: "Found our home between the basslines.",
        likes: 22400,
        comments: "890",
        timeAgo: "3 WEEKS AGO",
      ),
    ],
    reels: [
      ReelItem(
        id: "ar1",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/feed/new_feed1.jpg",
        views: "125K",
        caption: "Eclipse beams hitting different tonight ⚡",
        likes: 14500,
        musicTitle: "Stephan Bodzin • Singularity",
      ),
      ReelItem(
        id: "ar2",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/explore/club2.jpg",
        views: "88.4K",
        caption: "The drop that shook the floor 🎛️",
        likes: 9200,
        musicTitle: "Anyma • Consciousness",
      ),
      ReelItem(
        id: "ar3",
        videoUrl: "assets/home/video1.mp4",
        thumbnailUrl: "assets/explore/club8.jpg",
        views: "52.8K",
        caption: "Soundcheck before the doors open 🎚️",
        likes: 6100,
        musicTitle: "Solomun • Home",
      ),
    ],
    savedVenues: [
      {"name": "Bastian Garden City", "location": "Restaurant & Bar · Ashok Nagar", "image": "assets/explore/club2.jpg"},
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts1.jpg"},
      {"name": "Pangeo", "location": "Global Dining · Brigade Road", "image": "assets/post/posts2.jpg"},
    ],
  ),

  "isha.kapoor": UserProfileModel(
    username: "isha.kapoor",
    fullName: "Isha Kapoor",
    userType: "Titanium Member 💎",
    userAvatar: "assets/feed/feed2.jpg",
    category: "Fashion & Lifestyle • VIP Clubber",
    bio: "✨ Golden lights & Friday nights\n🍸 Cocktails, couture & late night drives\n🥂 Life is too short for bad music and average drinks\n📍 Mumbai • London",
    website: "instagram.com/isha.kapoor",
    postsCount: "36",
    followersCount: "52.4K",
    rawFollowersCount: 52400,
    followingCount: "419",
    nightsCount: "64",
    monthlyNights: "7",
    tier: "Platinum",
    monthlyVenues: "3",
    favouriteDj: "Elyx",
    weeklyActivity: [0.5, 0.6, 0.45, 0.75, 0.65, 0.85, 0.95],
    mutualFollowers: ["aarav.mehta", "maya.singh", "simran.k"],
    highlights: [
      HighlightModel(
        title: "Vibes ✨",
        coverImage: "assets/feed/new_feed2.jpg",
        storyImages: ["assets/feed/new_feed2.jpg", "assets/explore/club5.jpg"],
      ),
      HighlightModel(
        title: "Outfits 👗",
        coverImage: "assets/explore/club5.jpg",
        storyImages: ["assets/explore/club5.jpg", "assets/post/posts2.jpg"],
      ),
      HighlightModel(
        title: "Drinks 🍸",
        coverImage: "assets/explore/club4.jpg",
        storyImages: ["assets/explore/club4.jpg", "assets/post/posts5.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "i1",
        mediaList: [
          {"type": "image", "url": "assets/feed/new_feed2.jpg"},
          {"type": "image", "url": "assets/explore/club5.jpg"},
        ],
        captionHighlight: "Golden lights and good vibes",
        caption: "Friday nights are made for memories.",
        likes: 3000000,
        comments: "50M",
        timeAgo: "5 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "i2",
        mediaList: [
          {"type": "image", "url": "assets/explore/club5.jpg"},
        ],
        captionHighlight: "Glow Season",
        caption: "When the lighting is this good, you take ten photos.",
        likes: 42100,
        comments: "1.8K",
        timeAgo: "2 DAYS AGO",
      ),
      PostGridItem(
        id: "i3",
        mediaList: [
          {"type": "image", "url": "assets/explore/club4.jpg"},
          {"type": "image", "url": "assets/post/posts2.jpg"},
        ],
        captionHighlight: "Saturday Sanctuary",
        caption: "Dragonfly never disappoints. Signature martini kind of night. 🍸",
        likes: 38900,
        comments: "950",
        timeAgo: "4 DAYS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "i4",
        mediaList: [
          {"type": "image", "url": "assets/post/posts1.jpg"},
        ],
        captionHighlight: "Night Sparkle",
        caption: "Stepping out in metallic silver. ✨",
        likes: 51200,
        comments: "2.4K",
        timeAgo: "1 WEEK AGO",
      ),
    ],
    reels: [
      ReelItem(
        id: "ir1",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/feed/new_feed2.jpg",
        views: "210K",
        caption: "Golden hour directly into VIP nightlife ✨🥂",
        likes: 35000,
        musicTitle: "Peggy Gou • (It Goes Like) Nanana",
      ),
      ReelItem(
        id: "ir2",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/explore/club5.jpg",
        views: "142K",
        caption: "Friday glamour with the girls 🍾💃",
        likes: 21500,
        musicTitle: "Dua Lipa • Houdini (Club Mix)",
      ),
      ReelItem(
        id: "ir3",
        videoUrl: "assets/home/video1.mp4",
        thumbnailUrl: "assets/explore/club4.jpg",
        views: "95.4K",
        caption: "Midnight sparklers at Dragonfly ✨🍸",
        likes: 13200,
        musicTitle: "Calvin Harris • Miracle",
      ),
    ],
    savedVenues: [
      {"name": "Pangeo", "location": "Global Dining · Brigade Road", "image": "assets/post/posts2.jpg"},
      {"name": "Bastian Garden City", "location": "Bar & Lounge · MG Road", "image": "assets/post/posts6.jpg"},
      {"name": "Sunburn Union", "location": "Rooftop Bar · Koramangala", "image": "assets/post/posts6.jpg"},
    ],
  ),

  "vikram.s": UserProfileModel(
    username: "vikram.s",
    fullName: "Vikram Singhania",
    userType: "Founding Member 🏛️",
    userAvatar: "assets/feed/feed3.jpg",
    category: "Investor & Connoisseur",
    bio: "🎛️ Lost in the music • Lights down, volume up\n🌃 Angel Investor & Tech Builder\n🍾 Founding Member @ Login Club Network\n📍 Mumbai • Singapore",
    website: "vikramsinghania.co",
    postsCount: "44",
    followersCount: "18.9K",
    rawFollowersCount: 18900,
    followingCount: "295",
    nightsCount: "23",
    monthlyNights: "3",
    tier: "Silver",
    monthlyVenues: "2",
    favouriteDj: "Rhea",
    weeklyActivity: [0.2, 0.35, 0.3, 0.5, 0.4, 0.6, 0.55],
    mutualFollowers: ["aarav.mehta", "karan_beats", "rohan.dj"],
    highlights: [
      HighlightModel(
        title: "Sets 🎛️",
        coverImage: "assets/explore/club2.jpg",
        storyImages: ["assets/explore/club2.jpg", "assets/explore/club4.jpg"],
      ),
      HighlightModel(
        title: "Vinyl 🎵",
        coverImage: "assets/explore/club4.jpg",
        storyImages: ["assets/explore/club4.jpg", "assets/post/posts3.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "v1",
        mediaList: [
          {"type": "video", "url": "assets/feed/vidio1.mp4"},
        ],
        captionHighlight: "Lost in the music",
        caption: "Lights down, volume up.",
        likes: 100000,
        comments: "2M",
        timeAgo: "6 HOURS AGO",
        isVideo: true,
        isCarousel: true,
      ),
      PostGridItem(
        id: "v2",
        mediaList: [
          {"type": "image", "url": "assets/explore/club4.jpg"},
        ],
        captionHighlight: "Deep resonance",
        caption: "Analog synths hitting the sweet spot at 2 AM.",
        likes: 12800,
        comments: "390",
        timeAgo: "3 DAYS AGO",
      ),
    ],
    reels: [
      ReelItem(
        id: "vr1",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/explore/club4.jpg",
        views: "74.8K",
        caption: "When the analog bassline kicks in 🔊",
        likes: 8400,
        musicTitle: "Maceo Plex • Insomnia",
      ),
      ReelItem(
        id: "vr2",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/explore/club2.jpg",
        views: "112K",
        caption: "Vinyl set at 3 AM in antiSOCIAL 🎵",
        likes: 14200,
        musicTitle: "Bicep • Glue",
      ),
      ReelItem(
        id: "vr3",
        videoUrl: "assets/home/video1.mp4",
        thumbnailUrl: "assets/post/posts3.jpg",
        views: "48.9K",
        caption: "Rare synthesizer jam session 🎹",
        likes: 5600,
        musicTitle: "Kiasmos • Looped",
      ),
    ],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts4.jpg"},
      {"name": "Sunburn Union", "location": "Rooftop Bar · Koramangala", "image": "assets/post/posts3.jpg"},
    ],
  ),

  "maya.singh": UserProfileModel(
    username: "maya.singh",
    fullName: "Maya Singh",
    userType: "Gold Member 🥇",
    userAvatar: "assets/feed/feed1.jpg",
    category: "Visual Artist & DJ",
    bio: "Weekend energy ✨ Ready for unforgettable nights!\n🎨 Live visual projections & ambient techno\n🍹 Sunset cocktails to sunrise beats\n📍 Bandra, Mumbai",
    website: "mayasingh.art",
    postsCount: "19",
    followersCount: "9.2K",
    rawFollowersCount: 9200,
    followingCount: "512",
    nightsCount: "45",
    monthlyNights: "5",
    tier: "Gold",
    monthlyVenues: "2",
    favouriteDj: "Kairo",
    weeklyActivity: [0.3, 0.5, 0.4, 0.65, 0.55, 0.7, 0.8],
    mutualFollowers: ["isha.kapoor", "simran.k"],
    highlights: [
      HighlightModel(
        title: "Visuals 🎨",
        coverImage: "assets/explore/club6.jpg",
        storyImages: ["assets/explore/club6.jpg", "assets/explore/club7.jpg"],
      ),
      HighlightModel(
        title: "Sunsets 🌅",
        coverImage: "assets/explore/club8.jpg",
        storyImages: ["assets/explore/club8.jpg", "assets/post/posts5.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "m1",
        mediaList: [
          {"type": "image", "url": "assets/explore/club6.jpg"},
        ],
        captionHighlight: "Weekend energy",
        caption: "Ready for an unforgettable night! ✨",
        likes: 45000,
        comments: "12k",
        timeAgo: "8 HOURS AGO",
      ),
    ],
    reels: [
      ReelItem(
        id: "mr1",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/explore/club6.jpg",
        views: "34.1K",
        caption: "Visual synth experiment #VJ #Nightlife",
        likes: 4100,
        musicTitle: "Jon Hopkins • Emerald Rush",
      ),
      ReelItem(
        id: "mr2",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/explore/club8.jpg",
        views: "67.3K",
        caption: "Sunset stage lighting transition 🌅⚡",
        likes: 8300,
        musicTitle: "Lane 8 • Sunday Song",
      ),
    ],
    savedVenues: [
      {"name": "Bastian Garden City", "location": "Restaurant & Bar · Ashok Nagar", "image": "assets/post/posts5.jpg"},
      {"name": "Bastian Garden City", "location": "Bar & Lounge · MG Road", "image": "assets/post/posts6.jpg"},
    ],
  ),

  "rohan.dj": UserProfileModel(
    username: "rohan.dj",
    fullName: "Rohan Varma",
    userType: "Platinum Member 🎧",
    userAvatar: "assets/feed/feed2.jpg",
    category: "DJ & Electronic Producer",
    bio: "🎛️ Music Producer & Resident DJ\n🔥 Basslines, heavy synths & crowd energy\n📍 Touring: Mumbai • Bangalore • Goa • Delhi\n📩 Booking: bookings@rohandj.in",
    website: "soundcloud.com/rohandj",
    postsCount: "52",
    followersCount: "88.6K",
    rawFollowersCount: 88600,
    followingCount: "180",
    nightsCount: "120",
    monthlyNights: "14",
    tier: "Black Diamond",
    monthlyVenues: "5",
    favouriteDj: "Nova",
    weeklyActivity: [0.6, 0.7, 0.65, 0.85, 0.8, 0.95, 1.0],
    mutualFollowers: ["aarav.mehta", "vikram.s", "karan_beats"],
    highlights: [
      HighlightModel(
        title: "Tour ✈️",
        coverImage: "assets/explore/club10.jpg",
        storyImages: ["assets/explore/club10.jpg", "assets/explore/club1.jpg"],
      ),
      HighlightModel(
        title: "Studio 🎛️",
        coverImage: "assets/explore/club3.jpg",
        storyImages: ["assets/explore/club3.jpg", "assets/post/posts3.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "r1",
        mediaList: [
          {"type": "video", "url": "assets/intro.mp4"},
          {"type": "video", "url": "assets/feed/vidio1.mp4"},
        ],
        captionHighlight: "Vibe check",
        caption: "Nothing beats a good crowd and loud music. 🎵",
        likes: 88000,
        comments: "5.2k",
        timeAgo: "10 HOURS AGO",
        isVideo: true,
        isCarousel: true,
      ),
    ],
    reels: [
      ReelItem(
        id: "rr1",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/explore/club10.jpg",
        views: "180K",
        caption: "New unreleased ID live test 🔥 What do you think?",
        likes: 22000,
        musicTitle: "Rohan DJ • ID (Original Mix)",
      ),
      ReelItem(
        id: "rr2",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/explore/club1.jpg",
        views: "245K",
        caption: "Mainstage festival reaction in Goa 🌊🎧",
        likes: 38000,
        musicTitle: "Rohan DJ • Goa Sunset",
      ),
      ReelItem(
        id: "rr3",
        videoUrl: "assets/home/video1.mp4",
        thumbnailUrl: "assets/explore/club3.jpg",
        views: "89.2K",
        caption: "Late night studio modular synth session 🎛️",
        likes: 11400,
        musicTitle: "Rohan DJ • Modular Moods",
      ),
    ],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts1.jpg"},
      {"name": "Pangeo", "location": "Global Dining · Brigade Road", "image": "assets/post/posts2.jpg"},
    ],
  ),

  "simran.k": UserProfileModel(
    username: "simran.k",
    fullName: "Simran Kaur",
    userType: "Silver Member ⭐",
    userAvatar: "assets/feed/feed3.jpg",
    category: "Lounge Explorer & Lifestyle",
    bio: "🍹 Perfect evenings with great friends\n🌆 Rooftop lounges & chill melodic techno\n✨ Mumbai, IN",
    website: "simrank.bio",
    postsCount: "15",
    followersCount: "6.7K",
    rawFollowersCount: 6700,
    followingCount: "340",
    nightsCount: "58",
    monthlyNights: "6",
    tier: "Platinum",
    monthlyVenues: "3",
    favouriteDj: "Vybe",
    weeklyActivity: [0.45, 0.55, 0.5, 0.7, 0.6, 0.8, 0.75],
    mutualFollowers: ["isha.kapoor", "maya.singh"],
    highlights: [
      HighlightModel(
        title: "Lounges 🍸",
        coverImage: "assets/explore/club8.jpg",
        storyImages: ["assets/explore/club8.jpg", "assets/explore/club9.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "s1",
        mediaList: [
          {"type": "image", "url": "assets/explore/club8.jpg"},
          {"type": "video", "url": "assets/home/video1.mp4"},
          {"type": "image", "url": "assets/explore/club10.jpg"},
        ],
        captionHighlight: "Chilling vibes",
        caption: "Perfect evening with great friends. 🍹",
        likes: 22000,
        comments: "1.5k",
        timeAgo: "12 HOURS AGO",
        isCarousel: true,
      ),
    ],
    reels: [
      ReelItem(
        id: "sr1",
        videoUrl: "assets/home/video1.mp4",
        thumbnailUrl: "assets/explore/club8.jpg",
        views: "29.4K",
        caption: "Sunset cocktails into moonlight chats ✨",
        likes: 3100,
        musicTitle: "Tinlicker • Because You Move Me",
      ),
      ReelItem(
        id: "sr2",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/explore/club9.jpg",
        views: "44.8K",
        caption: "Sunburn Union skyline view at twilight 🏙️🍸",
        likes: 5200,
        musicTitle: "Nora En Pure • Come With Me",
      ),
    ],
    savedVenues: [
      {"name": "Sunburn Union", "location": "Rooftop Bar · Koramangala", "image": "assets/post/posts6.jpg"},
      {"name": "Pangeo", "location": "Global Dining · Brigade Road", "image": "assets/post/posts1.jpg"},
    ],
  ),

  "karan_beats": UserProfileModel(
    username: "karan_beats",
    fullName: "Karan Beats",
    userType: "Founding Member 🎚️",
    userAvatar: "assets/feed/feed1.jpg",
    category: "Audio Engineer & DJ",
    bio: "When the bass drops just right 🎛️💥\n🎹 Sound engineer & party enthusiast\n⚡ Catch me at Kitty Su & antiSOCIAL\n📍 Mumbai",
    website: "karanbeats.audio",
    postsCount: "63",
    followersCount: "125K",
    rawFollowersCount: 125000,
    followingCount: "210",
    nightsCount: "70",
    monthlyNights: "8",
    tier: "Gold",
    monthlyVenues: "4",
    favouriteDj: "Nova",
    weeklyActivity: [0.5, 0.4, 0.6, 0.55, 0.75, 0.7, 0.9],
    mutualFollowers: ["rohan.dj", "aarav.mehta", "vikram.s"],
    highlights: [
      HighlightModel(
        title: "Drops 💥",
        coverImage: "assets/explore/club1.jpg",
        storyImages: ["assets/explore/club1.jpg", "assets/explore/club2.jpg"],
      ),
      HighlightModel(
        title: "Gear 🎛️",
        coverImage: "assets/explore/club4.jpg",
        storyImages: ["assets/explore/club4.jpg", "assets/explore/club5.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "k1",
        mediaList: [
          {"type": "video", "url": "assets/intro.mp4"},
        ],
        captionHighlight: "Epic drop",
        caption: "When the bass drops just right. 🎛️",
        likes: 125000,
        comments: "8k",
        timeAgo: "14 HOURS AGO",
        isVideo: true,
      ),
    ],
    reels: [
      ReelItem(
        id: "kr1",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/explore/club1.jpg",
        views: "340K",
        caption: "Wait for the sub-bass kick at 0:15 💣",
        likes: 45000,
        musicTitle: "Karan Beats • Subwoofer Symphony",
      ),
      ReelItem(
        id: "kr2",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/explore/club4.jpg",
        views: "198K",
        caption: "Acoustic treatment test vs club sound 🎚️",
        likes: 29000,
        musicTitle: "Karan Beats • Frequency Test",
      ),
    ],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts4.jpg"},
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts1.jpg"},
    ],
  ),

  "bianca.arora": UserProfileModel(
    username: "bianca.arora",
    fullName: "Bianca Arora",
    userType: "Gold Member 🏆",
    userAvatar: "assets/social/bianca/p1.jpg",
    category: "Nightlife & Fashion • Bengaluru",
    bio: "✨ Weekends are for the dancefloor\n🍸 Golden hour, every hour\n📍 Bengaluru, India",
    website: "instagram.com/bianca.arora",
    postsCount: "18",
    followersCount: "12.8K",
    rawFollowersCount: 12800,
    followingCount: "312",
    nightsCount: "42",
    monthlyNights: "6",
    tier: "Gold",
    monthlyVenues: "3",
    favouriteDj: "Kyra",
    weeklyActivity: [0.4, 0.55, 0.5, 0.7, 0.65, 0.9, 1.0],
    mutualFollowers: ["aarav.mehta", "sparya", "sahej.garewall"],
    highlights: [
      HighlightModel(
        title: "Nights 🍾",
        coverImage: "assets/social/bianca/p2.jpg",
        storyImages: ["assets/social/bianca/p2.jpg", "assets/social/bianca/p3.jpg"],
      ),
      HighlightModel(
        title: "Crew 🔥",
        coverImage: "assets/social/bianca/p5.jpg",
        storyImages: ["assets/social/bianca/p5.jpg", "assets/social/bianca/p6.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "bp1",
        mediaList: [
          {"type": "image", "url": "assets/social/bianca/p2.jpg"},
          {"type": "image", "url": "assets/social/bianca/p3.jpg"},
          {"type": "image", "url": "assets/social/bianca/p4.jpg"},
        ],
        captionHighlight: "Weekend glow",
        caption: "Best nights are the ones we never planned. ✨",
        likes: 12400,
        comments: "486",
        timeAgo: "1 HOUR AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "bp2",
        mediaList: [
          {"type": "video", "url": "assets/social/bianca/v1.mp4"},
        ],
        captionHighlight: "After hours",
        caption: "When the DJ plays your song at 2 AM. 🎧",
        likes: 8900,
        comments: "312",
        timeAgo: "6 HOURS AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "bp3",
        mediaList: [
          {"type": "image", "url": "assets/social/bianca/p7.jpg"},
        ],
        captionHighlight: "Mirror moments",
        caption: "Fit check before the doors open. 💫",
        likes: 6700,
        comments: "224",
        timeAgo: "2 DAYS AGO",
      ),
    ],
    reels: [],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts1.jpg"},
    ],
  ),

  "daman.raj": UserProfileModel(
    username: "daman.raj",
    fullName: "Daman Raj",
    userType: "Platinum Member 💎",
    userAvatar: "assets/social/daman/p1.jpg",
    category: "Music & Travel • Bengaluru",
    bio: "🎧 Chasing sets across the city\n🍸 Table for one, crew for all\n📍 Bengaluru, India",
    website: "instagram.com/daman.raj",
    postsCount: "21",
    followersCount: "9.6K",
    rawFollowersCount: 9600,
    followingCount: "284",
    nightsCount: "38",
    monthlyNights: "5",
    tier: "Platinum",
    monthlyVenues: "4",
    favouriteDj: "Anyma",
    weeklyActivity: [0.35, 0.5, 0.45, 0.65, 0.6, 0.85, 0.95],
    mutualFollowers: ["aarav.mehta", "bianca.arora"],
    highlights: [
      HighlightModel(
        title: "Floors 🎧",
        coverImage: "assets/social/daman/p2.jpg",
        storyImages: ["assets/social/daman/p2.jpg", "assets/social/daman/p3.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "dp1",
        mediaList: [
          {"type": "image", "url": "assets/social/daman/p2.jpg"},
          {"type": "image", "url": "assets/social/daman/p3.jpg"},
        ],
        captionHighlight: "Floor was insane",
        caption: "Nothing but bass and good company tonight. 🔥",
        likes: 15600,
        comments: "624",
        timeAgo: "2 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "dp2",
        mediaList: [
          {"type": "video", "url": "assets/social/daman/v1.mp4"},
          {"type": "image", "url": "assets/social/daman/p4.jpg"},
        ],
        captionHighlight: "Back to back sets",
        caption: "Two venues, one night, zero regrets. 🍸",
        likes: 7300,
        comments: "245",
        timeAgo: "9 HOURS AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "dp3",
        mediaList: [
          {"type": "image", "url": "assets/social/daman/p5.jpg"},
        ],
        captionHighlight: "City lights",
        caption: "Late drive home with the bass still ringing. 🌃",
        likes: 5100,
        comments: "178",
        timeAgo: "3 DAYS AGO",
      ),
    ],
    reels: [],
    savedVenues: [
      {"name": "Pangeo", "location": "Global Dining · Brigade Road", "image": "assets/post/posts2.jpg"},
    ],
  ),

  "nehreet.kaur": UserProfileModel(
    username: "nehreet.kaur",
    fullName: "Nehreet Kaur Warraich",
    userType: "Silver Member ✨",
    userAvatar: "assets/social/nehreet/profile.jpg",
    category: "Events & Vibes • Bengaluru",
    bio: "🌅 Sunrises over bass drops\n💃 Dance it out, always\n📍 Bengaluru, India",
    website: "instagram.com/nehreet.kaur",
    postsCount: "14",
    followersCount: "7.2K",
    rawFollowersCount: 7200,
    followingCount: "198",
    nightsCount: "29",
    monthlyNights: "4",
    tier: "Silver",
    monthlyVenues: "2",
    favouriteDj: "Nova",
    weeklyActivity: [0.3, 0.4, 0.35, 0.6, 0.55, 0.8, 0.9],
    mutualFollowers: ["sparya", "bianca.arora"],
    highlights: [
      HighlightModel(
        title: "Sunrise 🌅",
        coverImage: "assets/social/sparya/p2.jpg",
        storyImages: ["assets/social/sparya/p2.jpg", "assets/social/sparya/p3.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "np1",
        mediaList: [
          {"type": "video", "url": "assets/social/nehreet/v1.mp4"},
        ],
        captionHighlight: "Main stage energy",
        caption: "Lost in the lights till sunrise. 🌅",
        likes: 9800,
        comments: "398",
        timeAgo: "3 HOURS AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "np2",
        mediaList: [
          {"type": "video", "url": "assets/social/nehreet/v2.mp4"},
        ],
        captionHighlight: "Squad goals",
        caption: "Same squad, new city, better stories. 💫",
        likes: 6400,
        comments: "201",
        timeAgo: "1 DAY AGO",
        isVideo: true,
      ),
    ],
    reels: [],
    savedVenues: [
      {"name": "Bastian Garden City", "location": "Restaurant & Bar · Ashok Nagar", "image": "assets/explore/club2.jpg"},
    ],
  ),

  "sahej.garewall": UserProfileModel(
    username: "sahej.garewall",
    fullName: "Sahej Garewall",
    userType: "Titanium Member 💎",
    userAvatar: "assets/social/sahej/p1.jpg",
    category: "VIP Tables & Travel • Bengaluru",
    bio: "🥂 Sparklers are my love language\n✈️ Clubbing city to city\n📍 Bengaluru, India",
    website: "instagram.com/sahej.garewall",
    postsCount: "27",
    followersCount: "18.4K",
    rawFollowersCount: 18400,
    followingCount: "341",
    nightsCount: "56",
    monthlyNights: "8",
    tier: "Titanium",
    monthlyVenues: "5",
    favouriteDj: "Tale of Us",
    weeklyActivity: [0.45, 0.6, 0.5, 0.75, 0.7, 0.9, 1.0],
    mutualFollowers: ["aarav.mehta", "isha.kapoor", "sparya"],
    highlights: [
      HighlightModel(
        title: "VIP 🥂",
        coverImage: "assets/social/sahej/p2.jpg",
        storyImages: ["assets/social/sahej/p2.jpg", "assets/social/sahej/p3.jpg"],
      ),
      HighlightModel(
        title: "Rooftops 🌇",
        coverImage: "assets/social/sahej/p5.jpg",
        storyImages: ["assets/social/sahej/p5.jpg", "assets/social/sahej/p6.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "sp1",
        mediaList: [
          {"type": "image", "url": "assets/social/sahej/p2.jpg"},
          {"type": "image", "url": "assets/social/sahej/p3.jpg"},
          {"type": "image", "url": "assets/social/sahej/p4.jpg"},
        ],
        captionHighlight: "Table booked",
        caption: "Sparklers, champagne and the whole crew. 🥂",
        likes: 21500,
        comments: "874",
        timeAgo: "4 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "sp2",
        mediaList: [
          {"type": "image", "url": "assets/social/sahej/p5.jpg"},
          {"type": "image", "url": "assets/social/sahej/p6.jpg"},
        ],
        captionHighlight: "Golden hour",
        caption: "Rooftop sundowns hit different. 🌇",
        likes: 13200,
        comments: "512",
        timeAgo: "12 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "sp3",
        mediaList: [
          {"type": "image", "url": "assets/social/sahej/p7.jpg"},
        ],
        captionHighlight: "Guest list",
        caption: "No line, no wait, all access. 🎟️",
        likes: 9400,
        comments: "302",
        timeAgo: "4 DAYS AGO",
      ),
    ],
    reels: [],
    savedVenues: [
      {"name": "Sunburn Union", "location": "Rooftop Bar · Koramangala", "image": "assets/post/posts6.jpg"},
    ],
  ),

  "sparya": UserProfileModel(
    username: "sparya",
    fullName: "Sparya",
    userType: "Founding Member 🥇",
    userAvatar: "assets/social/sparya/p1.jpg",
    category: "Dance & Music • Bengaluru",
    bio: "💃 Living for the closing set\n🎧 Techno, house, everything loud\n📍 Bengaluru, India",
    website: "instagram.com/sparya",
    postsCount: "16",
    followersCount: "11.1K",
    rawFollowersCount: 11100,
    followingCount: "256",
    nightsCount: "35",
    monthlyNights: "5",
    tier: "Black Diamond",
    monthlyVenues: "3",
    favouriteDj: "Fisher",
    weeklyActivity: [0.4, 0.5, 0.45, 0.7, 0.6, 0.85, 0.95],
    mutualFollowers: ["nehreet.kaur", "sahej.garewall"],
    highlights: [
      HighlightModel(
        title: "Neon 💜",
        coverImage: "assets/social/sparya/p2.jpg",
        storyImages: ["assets/social/sparya/p2.jpg", "assets/social/sparya/p3.jpg"],
      ),
      HighlightModel(
        title: "Closers 🎶",
        coverImage: "assets/social/sparya/p4.jpg",
        storyImages: ["assets/social/sparya/p4.jpg", "assets/social/sparya/p5.jpg"],
      ),
    ],
    posts: [
      PostGridItem(
        id: "sr1",
        mediaList: [
          {"type": "image", "url": "assets/social/sparya/p2.jpg"},
          {"type": "image", "url": "assets/social/sparya/p3.jpg"},
        ],
        captionHighlight: "Neon nights",
        caption: "Danced like nobody was watching. 💃",
        likes: 17800,
        comments: "663",
        timeAgo: "5 HOURS AGO",
        isCarousel: true,
      ),
      PostGridItem(
        id: "sr2",
        mediaList: [
          {"type": "video", "url": "assets/social/sparya/v1.mp4"},
        ],
        captionHighlight: "Closing set",
        caption: "The last track was worth staying for. 🎶",
        likes: 10400,
        comments: "356",
        timeAgo: "1 DAY AGO",
        isVideo: true,
      ),
      PostGridItem(
        id: "sr3",
        mediaList: [
          {"type": "image", "url": "assets/social/sparya/p6.jpg"},
        ],
        captionHighlight: "Crew night",
        caption: "The crew that raves together, stays together. 🔥",
        likes: 8600,
        comments: "287",
        timeAgo: "5 DAYS AGO",
      ),
    ],
    reels: [],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts4.jpg"},
    ],
  ),
};

UserProfileModel getUserProfile(String? username) {
  if (username == null || username.isEmpty) {
    return mockUserProfiles["advaith.srivatsa"]!;
  }
  final cleanName = username.trim().toLowerCase();
  if (mockUserProfiles.containsKey(cleanName)) {
    return mockUserProfiles[cleanName]!;
  }
  // Fallback profile if exact match isn't found
  return UserProfileModel(
    username: username,
    fullName: username.capitalizeFirst ?? username,
    userType: "VIP Member",
    userAvatar: "assets/home/advaith.jpg",
    category: "Nightlife & Music Creator",
    bio: "✨ Living for high frequency vibes & late nights.\n🍸 Mumbai Nightlife Enthusiast",
    website: "instagram.com/$username",
    postsCount: "12",
    followersCount: "4.5K",
    rawFollowersCount: 4500,
    followingCount: "280",
    nightsCount: "12",
    monthlyNights: "2",
    tier: "Member",
    monthlyVenues: "1",
    favouriteDj: "Nova",
    weeklyActivity: [0.2, 0.25, 0.3, 0.35, 0.3, 0.45, 0.5],
    mutualFollowers: ["aarav.mehta", "isha.kapoor"],
    highlights: [
      HighlightModel(
        title: "Highlights ✨",
        coverImage: "assets/explore/club2.jpg",
        storyImages: ["assets/explore/club2.jpg", "assets/explore/club4.jpg"],
      )
    ],
    posts: [
      PostGridItem(
        id: "fb1",
        mediaList: [
          {"type": "image", "url": "assets/post/posts1.jpg"},
        ],
        captionHighlight: "Great Night Out",
        caption: "Incredible energy tonight! 🥂",
        likes: 850,
        comments: "32",
        timeAgo: "1 DAY AGO",
      )
    ],
    reels: [
      ReelItem(
        id: "fbr1",
        videoUrl: "assets/intro.mp4",
        thumbnailUrl: "assets/post/posts1.jpg",
        views: "12.5K",
        caption: "Weekend recap 🔥",
        likes: 1200,
        musicTitle: "Original Audio",
      ),
      ReelItem(
        id: "fbr2",
        videoUrl: "assets/feed/vidio1.mp4",
        thumbnailUrl: "assets/post/posts4.jpg",
        views: "24.1K",
        caption: "Late night drop ⚡",
        likes: 2400,
        musicTitle: "Club ID",
      ),
    ],
    savedVenues: [
      {"name": "Juliet", "location": "Nightclub · MG Road", "image": "assets/post/posts1.jpg"},
    ],
  );
}

// ---------------------------------------------------------------------------
// Backend (JSON) -> UI models. The API's profile payload already uses the same
// key names as these models, so screens keep rendering exactly as before.
// ---------------------------------------------------------------------------

String _s(dynamic v, [String fallback = '']) => v == null ? fallback : v.toString();
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse(_s(v)) ?? 0;

PostGridItem postGridItemFromJson(Map<String, dynamic> j) {
  final media = (j['mediaList'] as List? ?? j['media'] as List? ?? const [])
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();
  return PostGridItem(
    id: _s(j['id']),
    mediaList: media,
    captionHighlight: _s(j['captionHighlight']),
    caption: _s(j['caption'] ?? j['description']),
    likes: _i(j['likes']),
    comments: _s(j['comments'], '0'),
    timeAgo: _s(j['timeAgo']),
    isVideo: j['isVideo'] == true,
    isCarousel: j['isCarousel'] == true,
    videoThumbnail: j['videoThumbnail'] as String?,
    likedByMe: j['likedByMe'] == true,
  );
}

ReelItem reelItemFromJson(Map<String, dynamic> j) => ReelItem(
      id: _s(j['id']),
      videoUrl: _s(j['videoUrl']),
      thumbnailUrl: _s(j['thumbnailUrl']),
      views: _s(j['views'], '0'),
      caption: _s(j['caption']),
      likes: _i(j['likes']),
      musicTitle: _s(j['musicTitle']),
    );

HighlightModel highlightFromJson(Map<String, dynamic> j) => HighlightModel(
      title: _s(j['title']),
      coverImage: _s(j['coverImage']),
      storyImages: (j['storyImages'] as List? ?? const []).map((e) => e.toString()).toList(),
    );

/// Builds the profile model from `GET /user/profile` or `GET /user/:id/profile`.
/// `savedVenues` / `savedEvents` become the `{name, location, image, ...}` maps
/// the Saved tabs already render (plus `id` so they can be un-saved via the API).
UserProfileModel userProfileFromJson(Map<String, dynamic> j) {
  List<Map<String, String>> saved(List? raw, bool isEvent) => (raw ?? const []).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        final images = (m['images'] as List? ?? const []);
        final image = _s(m['image'], images.isNotEmpty ? images.first.toString() : '');
        if (isEvent) {
          return <String, String>{
            'id': _s(m['id']),
            'name': _s(m['name']),
            'date': _s(m['shortDate'] ?? m['dateLabel']),
            'location': _s(m['location']),
            'image': image,
          };
        }
        final type = _s(m['venueType']);
        final loc = _s(m['location']);
        return <String, String>{
          'id': _s(m['id']),
          'name': _s(m['name']),
          'location': type.isEmpty ? loc : '$type · $loc',
          'image': image,
        };
      }).toList();

  return UserProfileModel(
    username: _s(j['username']),
    fullName: _s(j['fullName'] ?? j['name']),
    userType: _s(j['userType'], 'Member'),
    userAvatar: _s(j['userAvatar'] ?? j['avatar']),
    coverImage: _s(j['coverImage']),
    category: _s(j['category']),
    bio: _s(j['bio']),
    website: _s(j['website']),
    postsCount: _s(j['postsCount'], '0'),
    followersCount: _s(j['followersCount'], '0'),
    rawFollowersCount: _i(j['rawFollowersCount']),
    followingCount: _s(j['followingCount'], '0'),
    mutualFollowers: (j['mutualFollowers'] as List? ?? const []).map((e) => e.toString()).toList(),
    highlights: (j['highlights'] as List? ?? const []).map((e) => highlightFromJson(Map<String, dynamic>.from(e as Map))).toList(),
    posts: (j['posts'] as List? ?? const []).map((e) => postGridItemFromJson(Map<String, dynamic>.from(e as Map))).toList(),
    reels: (j['reels'] as List? ?? const []).map((e) => reelItemFromJson(Map<String, dynamic>.from(e as Map))).toList(),
    savedVenues: saved(j['savedVenues'] as List?, false),
    savedEvents: saved(j['savedEvents'] as List?, true),
    nightsCount: _s(j['nightsCount'], '0'),
    monthlyNights: _s(j['monthlyNights'], '0'),
    tier: _s(j['tier'], 'Member'),
    monthlyVenues: _s(j['monthlyVenues'], '0'),
    favouriteDj: _s(j['favouriteDj']),
    weeklyActivity: (j['weeklyActivity'] as List? ?? const []).isEmpty
        ? const [0.3, 0.5, 0.4, 0.7, 0.6, 0.9, 1.0]
        : (j['weeklyActivity'] as List).map((e) => (e as num).toDouble()).toList(),
    userId: _s(j['id'] ?? j['_id']),
    isFollowing: j['isFollowing'] == true,
  );
}
