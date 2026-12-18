import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Utils/motion.dart';
import 'events_page.dart';
import 'package:login/VenueScreens/venue_data_page.dart';
import 'event_data_page.dart';

class WishlistPage extends StatelessWidget {
  WishlistPage({super.key});

  final RxInt tabIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg2.jpeg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "WISHLIST",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TapScale(
                    onTap: () {
                      tabIndex.value = 0;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      decoration: tabIndex.value == 0 ? BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xffF9F9F9),
                            Color(0xff7A7B7F),
                          ],
                        ), // Light, slightly opaque background
                        borderRadius: BorderRadius.circular(20),
                      ) : BoxDecoration(
                        color: Colors.white.withOpacity(0.12), // Translucent dark appearance
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2), // Subtle border
                          width: 1,
                        ),
                      ),
                      child: Center(child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8, right: 15, left: 15),
                        child: Text("EVENTS", style: TextStyle(color: tabIndex.value == 0 ? Colors.black : const Color(0xffB3B3B3), fontSize: 12, fontWeight: tabIndex.value == 0 ? FontWeight.bold : null),),
                      )),
                    ),
                  ),
                  const SizedBox(width: 15),
                  TapScale(
                    onTap: () {
                      tabIndex.value = 1;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      decoration: tabIndex.value == 1 ? BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xffF9F9F9),
                            Color(0xff7A7B7F),
                          ],
                        ), // Light, slightly opaque background
                        borderRadius: BorderRadius.circular(20),
                      ) : BoxDecoration(
                        color: Colors.white.withOpacity(0.12), // Translucent dark appearance
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2), // Subtle border
                          width: 1,
                        ),
                      ),
                      child: Center(child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8, right: 15, left: 15),
                        child: Text("VENUE", style: TextStyle(color: tabIndex.value == 1 ? Colors.black : const Color(0xffB3B3B3), fontSize: 12, fontWeight: tabIndex.value == 1 ? FontWeight.bold : null),),
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: Obx(() {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: tabIndex.value == 0 ? const _EventsTabView() : const _VenueTabView(),
              );
            }),
          ),
        ],
      ),
    ));
  }
}

class _EventsTabView extends StatelessWidget {
  const _EventsTabView();

  static const List<Map<String, dynamic>> dummyEvents = [
    {
      "eventName": "Neon Nights Festival",
      "location": "Juliet · 1 MG Mall, MG Road",
      "timing": "24th Oct, 8:00 PM",
      "price": "₹1,500 onwards",
      "type": "Music Festival",
      "description": "Experience the ultimate neon glow party with top DJs and immersive visuals.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social1.jpeg"},
        {"type": "image", "url": "assets/social/social2.jpeg"},
      ],
      "images": ["assets/social/social1.jpeg"],
    },
    {
      "eventName": "Underground Techno",
      "location": "Pangeo · Forum Rex Walk",
      "timing": "31st Oct, 10:00 PM",
      "price": "₹2,000 onwards",
      "type": "Club Night",
      "description": "Deep bass, laser shows, and non-stop techno till dawn.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social3.jpeg"},
        {"type": "image", "url": "assets/social/social4.jpeg"},
      ],
      "images": ["assets/social/social3.jpeg"],
    },
    {
      "eventName": "Sunset Rooftop Party",
      "location": "Sunburn Union · Koramangala",
      "timing": "2nd Nov, 5:00 PM",
      "price": "₹3,000 for two",
      "type": "Live Music",
      "description": "Chill vibes, cocktails, and sunset views with acoustic live music.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social6.jpeg"},
        {"type": "image", "url": "assets/social/social7.jpeg"},
      ],
      "images": ["assets/social/social6.jpeg"],
    },
    {
      "eventName": "Midnight Masquerade",
      "location": "Cavore by Sourberry · Ashok Nagar",
      "timing": "8th Nov, 9:00 PM",
      "price": "₹5,000 per couple",
      "type": "Gala",
      "description": "A mysterious night of elegance, masks, and premium champagne.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social14.jpeg"},
        {"type": "image", "url": "assets/social/social15.jpeg"},
      ],
      "images": ["assets/social/social14.jpeg"],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dummyEvents.length,
      itemBuilder: (context, index) {
        final event = dummyEvents[index];
        return GestureDetector(
          onTap: () => Get.to(() => EventDataPage(
            eventName: event['eventName'],
            location: event['location'],
            timing: event['timing'],
            price: event['price'],
            type: event['type'],
            description: event['description'],
            mediaList: event['mediaList'],
            images: event['images'],
          )),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: AssetImage(event['images'][0]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['eventName'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              event['timing'],
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VenueTabView extends StatelessWidget {
  const _VenueTabView();

  static const List<Map<String, dynamic>> dummyVenues = [
    {
      "venueName": "Juliet",
      "location": "1 MG Mall, MG Road",
      "rating": "4.8",
      "price": "₹1,500 onwards",
      "type": "Night Club",
      "description": "Premium nightclub with the best sound system in the city.",
      "timing": "10:00 PM - 3:00 AM",
      "mediaList": [
        {"type": "image", "url": "assets/social/social9.jpeg"},
        {"type": "image", "url": "assets/social/social10.jpeg"},
      ],
      "images": ["assets/social/social9.jpeg"],
    },
    {
      "venueName": "Pangeo",
      "location": "Forum Rex Walk, Brigade Road",
      "rating": "4.6",
      "price": "₹1,200 onwards",
      "type": "Pub & Lounge",
      "description": "A chill lounge with great cocktails and neon aesthetic.",
      "timing": "9:00 PM - 2:30 AM",
      "mediaList": [
        {"type": "image", "url": "assets/social/social11.jpeg"},
        {"type": "image", "url": "assets/social/social12.jpeg"},
      ],
      "images": ["assets/social/social11.jpeg"],
    },
    {
      "venueName": "Bastian Garden City",
      "location": "St Mark's Road, Ashok Nagar",
      "rating": "4.9",
      "price": "₹4,000 for two",
      "type": "Fine Dining",
      "description": "Exquisite fine dining experience with a curated tasting menu.",
      "timing": "7:00 PM - 11:30 PM",
      "mediaList": [
        {"type": "image", "url": "assets/social/social17.jpeg"},
      ],
      "images": ["assets/social/social17.jpeg"],
    },
    {
      "venueName": "Sunburn Union",
      "location": "Mantri Avenue, Koramangala",
      "rating": "4.5",
      "price": "₹2,500 for two",
      "type": "Beachfront Lounge",
      "description": "Relaxing lounge overlooking the ocean with signature cocktails.",
      "timing": "5:00 PM - 1:00 AM",
      "mediaList": [
        {"type": "image", "url": "assets/social/social6.jpeg"},
      ],
      "images": ["assets/social/social6.jpeg"],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dummyVenues.length,
      itemBuilder: (context, index) {
        final venue = dummyVenues[index];
        return GestureDetector(
          onTap: () => Get.to(() => VenueDataPage(
            venueName: venue['venueName'],
            location: venue['location'],
            rating: venue['rating'],
            price: venue['price'],
            type: venue['type'],
            description: venue['description'],
            timing: venue['timing'],
            mediaList: venue['mediaList'],
            images: venue['images'],
          )),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: AssetImage(venue['images'][0]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              venue['venueName'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              venue['location'],
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
