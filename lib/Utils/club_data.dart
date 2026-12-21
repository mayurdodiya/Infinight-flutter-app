import 'package:login/Services/api.dart';
import 'package:login/Services/api_client.dart';

/// Null-safe readers for backend JSON (values may be null / num / String).
String dstr(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  final s = v.toString();
  return s.isEmpty ? fallback : s;
}

Map<String, dynamic> dmap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

List<Map<String, dynamic>> dlist(dynamic v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : <Map<String, dynamic>>[];

/// Human readable message for any error thrown by the API layer.
String apiErr(Object e, [String fallback = 'Something went wrong. Please try again.']) =>
    e is ApiException ? e.message : fallback;

List<String> dstrings(dynamic v) =>
    v is List ? v.map((e) => e.toString()).toList() : <String>[];

/// Backend-driven app configuration (ticker + venue category pills),
/// loaded once and shared by Home and Explore. Falls back to the bundled
/// defaults in [ClubData] until (or if) the request fails.
class AppConfigCache {
  AppConfigCache._();

  static List<String> ticker = ClubData.tickerMessages;
  static List<String> categories = ClubData.venueCategories;
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      final cfg = await Api.appConfig();
      final t = dstrings(cfg['tickerMessages']);
      final c = dstrings(cfg['venueCategories']);
      if (t.isNotEmpty) ticker = t;
      if (c.isNotEmpty) categories = c;
      _loaded = true;
    } catch (_) {
      // keep defaults
    }
  }
}

/// Central demo dataset for the Home, Venue and Subscription screens.
///
/// Every entry points at the poster artwork and clips in `assets/newImages/`,
/// so the app looks populated and realistic while testing instead of showing
/// three repeated placeholder cards.
class ClubData {
  ClubData._();

  static const String _img = 'assets/newImages';

  /// Real venue photography supplied for the five mapped venues.
  static const String _vimg = 'assets/newVenueImages';

  /// Menu artwork supplied per venue, in `assets/newMenuImages/`.
  static const String _mimg = 'assets/newMenuImages';

  static const List<String> posters = [
    '$_img/venue_1.jpg',
    '$_img/venue_2.jpg',
    '$_img/venue_3.jpg',
    '$_img/venue_4.jpg',
    '$_img/venue_5.jpg',
    '$_img/venue_6.jpg',
    '$_img/venue_7.jpg',
    '$_img/venue_8.jpg',
    '$_img/venue_9.jpg',
    '$_img/venue_10.jpg',
    '$_img/venue_11.jpg',
    '$_img/venue_12.jpg',
    '$_img/venue_13.jpg',
    '$_img/venue_14.jpg',
  ];

  static const List<String> clips = [
    '$_img/clip_1.mp4',
    '$_img/clip_2.mp4',
    '$_img/clip_3.mp4',
    '$_img/clip_4.mp4',
  ];

  /// Rolling "happening right now" strip shown on Home and the Venue tab.
  static const List<String> tickerMessages = [
    'DJ Kyra @ Juliet tonight',
    '1.4k inside Sunburn Union',
    'Tables filling · Pangeo',
    'Cavore · open skies now',
    'Gold members skip the queue',
    'Bastian Garden City · live music',
    'Happy hours till midnight',
  ];

  /// Hero offer banners — the swipeable carousel directly under the search bar.
  static const List<Map<String, String>> offers = [
    {
      'title': 'Juliet Sundays',
      'subtitle': 'Flat 40% off on tables before 11 PM',
      'code': 'JUL40',
      'venue': 'Juliet · 1 MG Mall, MG Road',
      'date': 'SUN, 11 OCT',
      'image': '$_vimg/juliet.jpg',
      'tag': 'LIMITED',
    },
    {
      'title': 'Pangeo · Global Dining',
      'subtitle': 'Free entry for the first 100 members',
      'code': 'PANG100',
      'venue': 'Pangeo · Forum Rex Walk',
      'date': 'FRI, 09 OCT',
      'image': '$_vimg/pangeo.jpg',
      'tag': 'TONIGHT',
    },
    {
      'title': 'Gold Member Hour',
      'subtitle': '1 + 1 on every signature cocktail',
      'code': 'GOLDHR',
      'venue': 'All partner venues',
      'date': 'EVERY THU',
      'image': '$_vimg/Cavore.jpg',
      'tag': 'MEMBERS',
    },
    {
      'title': 'Sunburn Union Sundays',
      'subtitle': 'Buy 2 passes, get the third free',
      'code': 'SUNB3',
      'venue': 'Sunburn Union · Koramangala',
      'date': 'SUN, 11 OCT',
      'image': '$_vimg/Sunburn-Union.jpg',
      'tag': 'HOT',
    },
  ];

  /// Compact cards for the "Trending Tonight" rail.
  static const List<Map<String, String>> trending = [
    {
      'name': 'Juliet',
      'sub': '1 MG Mall, MG Road',
      'image': '$_vimg/juliet.jpg',
      'rating': '4.5',
      'going': '1.4k going',
    },
    {
      'name': 'Pangeo',
      'sub': 'Forum Rex Walk, Brigade Road',
      'image': '$_vimg/pangeo.jpg',
      'rating': '4.2',
      'going': '980 going',
    },
    {
      'name': 'Bastian Garden City',
      'sub': "St Mark's Road, Ashok Nagar",
      'image': '$_vimg/Bastian-Garden-City.jpg',
      'rating': '4.4',
      'going': '760 going',
    },
    {
      'name': 'Cavore by Sourberry',
      'sub': 'Field Marshal Cariappa Rd',
      'image': '$_vimg/Cavore.jpg',
      'rating': '4.6',
      'going': '1.1k going',
    },
    {
      'name': 'Sunburn Union',
      'sub': 'Mantri Avenue, Koramangala',
      'image': '$_vimg/Sunburn-Union.jpg',
      'rating': '4.3',
      'going': '2.3k going',
    },
  ];

  /// "Near You" list rows on Home.
  static const List<Map<String, String>> nearYou = [
    {
      'name': 'Juliet',
      'sub': '1 MG Mall, MG Road · 1.2 km',
      'image': '$_vimg/juliet.jpg',
      'price': '₹3,000',
      'rating': '4.5',
      'status': 'OPEN NOW',
      'slots': 'Tables left · 6',
    },
    {
      'name': 'Pangeo',
      'sub': 'Brigade Road · 1.8 km',
      'image': '$_vimg/pangeo.jpg',
      'price': '₹4,000',
      'rating': '4.2',
      'status': 'FILLING FAST',
      'slots': 'Tables left · 2',
    },
    {
      'name': 'Bastian Garden City',
      'sub': 'St Mark’s Road · 2.0 km',
      'image': '$_vimg/Bastian-Garden-City.jpg',
      'price': '₹3,000',
      'rating': '4.4',
      'status': 'OPEN NOW',
      'slots': 'Tables left · 9',
    },
    {
      'name': 'Cavore by Sourberry',
      'sub': 'Ashok Nagar · 2.3 km',
      'image': '$_vimg/Cavore.jpg',
      'price': '₹5,500',
      'rating': '4.6',
      'status': 'OPENS 12 PM',
      'slots': 'Tables left · 14',
    },
    {
      'name': 'Sunburn Union',
      'sub': 'Koramangala · 4.6 km',
      'image': '$_vimg/Sunburn-Union.jpg',
      'price': '₹3,500',
      'rating': '4.3',
      'status': 'OPEN NOW',
      'slots': 'Tables left · 11',
    },
  ];

  /// Venue-tab categories (the pill row from the reference).
  static const List<String> venueCategories = [
    'All',
    'Popular',
    'Trending',
    'Rooftop',
    'Techno',
    'Lounge',
  ];

  /// Full venue records powering the poster deck on the Venue tab.
  /// `category` matches [venueCategories] so the pills actually filter.
  static const List<Map<String, dynamic>> venues = [
    // Real Bengaluru venues, seeded from their Google Maps listings.
    // `images` holds every photo for that venue — the deck card uses `image`
    // (the first entry) and the detail page gallery uses the whole list.
    {
      'name': 'Juliet',
      'tagline': '2026 · Afro House / Commercial · Till Late',
      'location': '1 MG Mall, Trinity Circle, MG Road',
      'rating': '4.5',
      'distance': '1.2 km',
      'price': '₹3,000 for two',
      'image': '$_vimg/juliet.jpg',
      'images': [
        '$_vimg/juliet.jpg',
        '$_vimg/juliet2.jpg',
        '$_vimg/juliet3.jpg',
      ],
      'video': '$_img/clip_1.mp4',
      'category': ['All', 'Trending', 'Rooftop'],
      'description':
          'The rooftop bar at the centre of the city nightlife — Afro house and commercial beats on the 5th floor of 1 MG Mall, with the grid glowing underneath.',
    },
    {
      'name': 'Pangeo',
      'tagline': '2026 · Global Dining / Cocktails · Till 1 AM',
      'location': 'Forum Rex Walk, Brigade Road',
      'rating': '4.2',
      'distance': '1.8 km',
      'price': '₹4,000 for two',
      'image': '$_vimg/pangeo.jpg',
      'images': [
        '$_vimg/pangeo.jpg',
        '$_vimg/pangeo1.jpg',
        '$_vimg/pangeo2.jpg',
        '$_vimg/pangeo3.jpg',
      ],
      'video': '$_img/clip_2.mp4',
      'category': ['All', 'Popular', 'Rooftop'],
      'description':
          'Electric Soul on the 4th floor of Forum Rex Walk — global gastronomics, a hand-picked cellar and cocktails built on rare spirits and house-made tinctures.',
    },
    {
      'name': 'Bastian Garden City',
      'tagline': '2026 · Asian / Chinese / Seafood · Live Music',
      'location': "St Mark's Road, Ashok Nagar",
      'rating': '4.4',
      'distance': '2.0 km',
      'price': '₹3,000 for two',
      'image': '$_vimg/Bastian-Garden-City.jpg',
      'images': [
        '$_vimg/Bastian-Garden-City.jpg',
        '$_vimg/Bastian-Garden-City1.jpg',
        '$_vimg/Bastian-Garden-City3.jpg',
        '$_vimg/Bastian-Garden-City4.jpg',
      ],
      'video': '$_img/clip_3.mp4',
      'category': ['All', 'Popular'],
      'description':
          'The Garden City outpost of Bastian — Asian, Chinese and seafood plates with live music most nights and a kitchen worth booking ahead for.',
    },
    {
      'name': 'Cavore by Sourberry',
      'tagline': '2026 · Luxury Dining / Nightlife · Till 12:30 AM',
      'location': 'Field Marshal Cariappa Rd, Ashok Nagar',
      'rating': '4.6',
      'distance': '2.3 km',
      'price': '₹5,500 for two',
      'image': '$_vimg/Cavore.jpg',
      'images': [
        '$_vimg/Cavore.jpg',
        '$_vimg/Cavore1.jpg',
        '$_vimg/Cavore2.jpg',
        '$_vimg/Cavore5.jpg',
      ],
      'video': '$_img/clip_4.mp4',
      'category': ['All', 'Trending'],
      'description':
          'Seventeen thousand square feet of fine dining that blurs into nightlife — a Michelin-star-inspired tasting menu, open skies and cocktails that run late. Closed Mondays.',
    },
    {
      'name': 'Sunburn Union',
      'tagline': '2026 · Electronic / Open Air · Till Late',
      'location': 'Mantri Avenue, Koramangala',
      'rating': '4.3',
      'distance': '4.6 km',
      'price': '₹3,500 for two',
      'image': '$_vimg/Sunburn-Union.jpg',
      'images': [
        '$_vimg/Sunburn-Union.jpg',
        '$_vimg/Sunburn-Union1.jpg',
        '$_vimg/Sunburn-Union3.jpg',
        '$_vimg/Sunburn-Union5.jpg',
      ],
      'video': '$_img/clip_1.mp4',
      'category': ['All', 'Trending'],
      'description':
          'Sunburn Union off Mantri Avenue — the Koramangala address for open-air electronic sets, minutes from Passport Office and busiest when the city wakes up.',
    },
  ];

  /// Subscription tiers for the Club Pass screen.
  static const List<Map<String, dynamic>> plans = [
    {
      'name': 'Silver',
      'price': '₹999',
      'period': '/ month',
      'blurb': 'Your entry into the club',
      'tone': 'silver',
      'popular': false,
      'perks': [
        'Skip the line at 20+ clubs',
        '10% off at partner venues',
        'Community events access',
        '1 complimentary drink monthly',
      ],
    },
    {
      'name': 'Gold',
      'price': '₹2,499',
      'period': '/ month',
      'blurb': 'Most chosen by members',
      'tone': 'gold',
      'popular': true,
      'perks': [
        'Free entry at every partner club',
        '25% off bookings & bottle service',
        'Members-only guest list',
        'Meet & greet with resident DJs',
      ],
    },
    {
      'name': 'Diamond',
      'price': '₹5,999',
      'period': '/ month',
      'blurb': 'The 1% of the 1%',
      'tone': 'platinum',
      'popular': false,
      'perks': [
        'Everything in Gold, uncapped',
        'Guaranteed VIP table on request',
        'Private event hosting credits',
        'Concierge on call, 24 × 7',
      ],
    },
  ];

  /// Membership benefit tiles below the plans.
  static const List<Map<String, String>> benefits = [
    {
      'title': 'Live DJ Sets',
      'body': 'Top international & local DJs every single weekend.',
      'icon': 'music',
    },
    {
      'title': 'VIP Lounges',
      'body': 'Premium seating with dedicated bottle service.',
      'icon': 'crown',
    },
    {
      'title': 'Themed Nights',
      'body': 'Spectacular themed nights from retro to neon.',
      'icon': 'sparkle',
    },
    {
      'title': 'Private Bookings',
      'body': 'Reserve an entire venue for your own party.',
      'icon': 'lock',
    },
  ];

  /// Menu pages per venue, keyed by venue name. One entry per supplied
  /// artwork file — the venue detail page renders these as cards and opens
  /// the fullscreen viewer on tap. Resolve one with [menuFor].
  static const Map<String, List<Map<String, String>>> venueMenus = {
    'Juliet': [
      {
        'title': 'Cocktails & Bar',
        'chipTitle': 'Cocktails',
        'image': '$_mimg/juliet-menu1.png',
        'tag': 'BEVERAGES',
        'description': 'Signature cocktails, crafted spirits & curated mixes',
        'priceRange': '₹595 - ₹695',
      },
      {
        'title': 'Small Plates & Snacks',
        'chipTitle': 'Small Plates',
        'image': '$_mimg/juliet-menu2.png',
        'tag': 'APPETIZERS',
        'description': 'Crispy bites, fries & bar snacks to share',
        'priceRange': '₹345 - ₹525',
      },
    ],
    'Pangeo': [
      {
        'title': 'Wood-Fired Pizza',
        'chipTitle': 'Pizza',
        'image': '$_mimg/pangeo-menu1.png',
        'tag': 'SPECIALS',
        'description': 'Thin-crust pizzas straight from the wood-fired oven',
        'priceRange': '₹425 - ₹725',
      },
      {
        'title': 'Global Starters',
        'chipTitle': 'Starters',
        'image': '$_mimg/pangeo-menu2.png',
        'tag': 'APPETIZERS',
        'description': 'Flatbreads, small plates & continental starters',
        'priceRange': '₹495 - ₹895',
      },
      {
        'title': 'Mains & Desserts',
        'chipTitle': 'Mains',
        'image': '$_mimg/pangeo-menu3.png',
        'tag': 'MAINS',
        'description': 'Slow-cooked mains and a dessert list to finish',
        'priceRange': '₹595 - ₹1,150',
      },
    ],
    'Bastian Garden City': [
      {
        'title': 'European Classics',
        'chipTitle': 'European',
        'image': '$_mimg/Bastian-Garden-City-menu1.png',
        'tag': 'MAINS',
        'description': 'Wood-fired grills, pasta & continental mains',
        'priceRange': '₹650 - ₹1,400',
      },
      {
        'title': 'Bar & Cocktails',
        'chipTitle': 'Bar',
        'image': '$_mimg/Bastian-Garden-City-menu2.png',
        'tag': 'BEVERAGES',
        'description': 'Garden bar classics, cocktails & mocktails',
        'priceRange': '₹495 - ₹795',
      },
    ],
    'Cavore by Sourberry': [
      {
        'title': 'Continental & Italian',
        'chipTitle': 'Continental',
        'image': '$_mimg/Cavore-menu1.png',
        'tag': 'MAINS',
        'description': 'Wood-fired pizzas, pasta & continental mains',
        'priceRange': '₹700 - ₹1,600',
      },
      {
        'title': 'Rooftop Bar Menu',
        'chipTitle': 'Bar',
        'image': '$_mimg/Cavore-menu2.png',
        'tag': 'BEVERAGES',
        'description': 'Signature cocktails, beers & rooftop snacks',
        'priceRange': '₹595 - ₹995',
      },
    ],
    'Sunburn Union': [
      {
        'title': 'Asian & Continental',
        'chipTitle': 'Asian',
        'image': '$_mimg/Sunburn-Union-menu1.png',
        'tag': 'MAINS',
        'description': 'Small plates, Asian curries & continental mains',
        'priceRange': '₹525 - ₹1,250',
      },
      {
        'title': 'Bar Snacks',
        'chipTitle': 'Snacks',
        'image': '$_mimg/Sunburn-Union-menu2.png',
        'tag': 'APPETIZERS',
        'description': 'Chilli wings, sliders & sharing plates',
        'priceRange': '₹345 - ₹695',
      },
      {
        'title': 'Cocktails & Mocktails',
        'chipTitle': 'Cocktails',
        'image': '$_mimg/Sunburn-Union-menu3.png',
        'tag': 'BEVERAGES',
        'description': 'Rooftop cocktails, mocktails & fine spirits',
        'priceRange': '₹495 - ₹895',
      },
    ],
  };

  /// Used only when a venue name/location is not one of the five mapped
  /// venues, so an unrecognised value still renders a full menu.
  static const List<Map<String, String>> _fallbackMenu = [
    {
      'title': 'Cocktails & Bar',
      'chipTitle': 'Cocktails',
      'image': 'assets/menu/menu_cocktails.png',
      'tag': 'BEVERAGES',
      'description': 'Signature cocktails, crafted spirits & curated mixes',
      'priceRange': '₹595 - ₹695',
    },
    {
      'title': 'Pav Bhaji',
      'chipTitle': 'Pav Bhaji',
      'image': 'assets/menu/menu_pav_bhaji.png',
      'tag': 'SPECIALS',
      'description': 'Bengaluru style small plates, cheese & Jain specialties',
      'priceRange': '₹325 - ₹475',
    },
    {
      'title': 'Small Plates',
      'chipTitle': 'Small Plates',
      'image': 'assets/menu/menu_small_plates.png',
      'tag': 'APPETIZERS',
      'description': 'Crispy bites, tandoori tikka & gourmet starters',
      'priceRange': '₹345 - ₹525',
    },
    {
      'title': 'Main Course',
      'chipTitle': 'Main Course',
      'image': 'assets/menu/menu_main_course.png',
      'tag': 'MAINS',
      'description': 'Rich curries, slow-cooked dal makhani & steamed rice',
      'priceRange': '₹195 - ₹725',
    },
  ];

  /// Resolves the menu pages for [venueOrLocation]. Accepts a bare venue name
  /// (`Juliet`) or a location string that contains one
  /// (`Sunburn Union · Koramangala`), falling back to [_fallbackMenu].
  static List<Map<String, String>> menuFor(String? venueOrLocation) {
    final query = venueOrLocation?.trim().toLowerCase() ?? '';
    if (query.isEmpty) return _fallbackMenu;
    for (final entry in venueMenus.entries) {
      if (query.contains(entry.key.toLowerCase())) return entry.value;
    }
    return _fallbackMenu;
  }
}
