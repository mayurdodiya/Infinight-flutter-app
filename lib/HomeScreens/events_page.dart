import 'dart:ui';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/social_page.dart'; // for FeedVideoPlayer
import 'package:login/HomeScreens/event_data_page.dart';
import '../Utils/motion.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final List<Map<String, dynamic>> dummyEvents = [
    {
      "eventName": "Neon Nights Festival",
      "organizer": "Infinight Presents",
      "date": "SAT, 25 AUG • 8:00 PM",
      "location": "Juliet · 1 MG Mall, MG Road",
      "description": "Experience the ultimate neon glow party with top DJs and immersive visuals.",
      "mediaList": [
        {"type": "video", "url": "assets/social/social5.mp4"},
        {"type": "image", "url": "assets/social/social1.jpeg"},
        {"type": "image", "url": "assets/social/social2.jpeg"},
      ],
      "price": "₹1,500 onwards",
      "interested": "2.5k Interested",
    },
    {
      "eventName": "Underground Techno",
      "organizer": "Bass Drop",
      "date": "FRI, 31 AUG • 10:00 PM",
      "location": "Pangeo · Forum Rex Walk",
      "description": "Deep bass, laser shows, and non-stop techno till dawn.",
      "mediaList": [
        {"type": "video", "url": "assets/social/social8.mp4"},
        {"type": "image", "url": "assets/social/social3.jpeg"},
        {"type": "image", "url": "assets/social/social4.jpeg"},
      ],
      "price": "₹2,000 onwards",
      "interested": "1.2k Interested",
    },
    {
      "eventName": "Sunset Rooftop Party",
      "organizer": "SkyHigh Events",
      "date": "SUN, 2 SEP • 5:00 PM",
      "location": "Sunburn Union · Koramangala",
      "description": "Chill vibes, cocktails, and sunset views with acoustic live music.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social6.jpeg"},
        {"type": "video", "url": "assets/social/social13.mp4"},
        {"type": "image", "url": "assets/social/social7.jpeg"},
      ],
      "price": "₹3,000 for two",
      "interested": "800 Interested",
    },
    {
      "eventName": "Midnight Masquerade",
      "organizer": "Elite Ent.",
      "date": "SAT, 8 SEP • 9:00 PM",
      "location": "Cavore by Sourberry · Ashok Nagar",
      "description": "A mysterious night of elegance, masks, and premium champagne.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social9.jpeg"},
        {"type": "image", "url": "assets/social/social10.jpeg"},
      ],
      "price": "₹5,000 per couple",
      "interested": "3.1k Interested",
    },
    {
      "eventName": "Sunday Sundowner",
      "organizer": "Beachside Vibes",
      "date": "SUN, 9 SEP • 4:00 PM",
      "location": "Bastian Garden City · St Mark's Road",
      "description": "End the weekend right with tropical house music and ocean views.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social11.jpeg"},
        {"type": "image", "url": "assets/social/social12.jpeg"},
      ],
      "price": "₹2,500 onwards",
      "interested": "1.8k Interested",
    },
    {
      "eventName": "Bollywood Retro Night",
      "organizer": "Desi Swag",
      "date": "FRI, 14 SEP • 8:30 PM",
      "location": "Juliet · 1 MG Mall, MG Road",
      "description": "Dance to the iconic hits of the 80s and 90s Bollywood.",
      "mediaList": [
        {"type": "image", "url": "assets/social/social14.jpeg"},
        {"type": "image", "url": "assets/social/social15.jpeg"},
        {"type": "image", "url": "assets/social/social17.jpeg"},
      ],
      "price": "₹1,000 entry",
      "interested": "4.5k Interested",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg2.jpeg'),
          fit: BoxFit.cover,
          opacity: 0.9,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: const Text(
            "Events You Will Love",
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          itemCount: dummyEvents.length,
          itemBuilder: (context, index) {
            final event = dummyEvents[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 25.0),
              child: GestureDetector(
                onTap: () {
                  Get.to(
                    () => EventDataPage(
                      eventName: event['eventName'],
                      location: event['location'],
                      timing: event['date'],
                      price: event['price'],
                      type: "Event",
                      description: event['description'],
                      mediaList: event['mediaList'],
                    ),
                    transition: Transition.fadeIn,
                  );
                },
                child: EventWidget(
                  event: event,
                ),
              ).heroEntrance(delay: Motion.staggerStep * index),
            );
          },
        ),
      ),
    );
  }
}

class EventWidget extends StatefulWidget {
  final Map<String, dynamic> event;

  const EventWidget({super.key, required this.event});

  @override
  State<EventWidget> createState() => _EventWidgetState();
}

class _EventWidgetState extends State<EventWidget> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final mediaList = widget.event["mediaList"] as List;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Media Carousel
              SizedBox(
                height: Get.width * 0.7,
                child: Stack(
                  children: [
                    CarouselSlider(
                      options: CarouselOptions(
                        height: Get.width * 0.7,
                        autoPlay: false,
                        viewportFraction: 1.0,
                        enableInfiniteScroll: false,
                        onPageChanged: (index, reason) {
                          setState(() {
                            currentIndex = index;
                          });
                        },
                      ),
                      items: mediaList.asMap().entries.map((entry) {
                        final mediaIndex = entry.key;
                        final media = entry.value;
                        if (media["type"] == "video") {
                          return FeedVideoPlayer(
                            videoUrl: media["url"],
                            autoPlay: currentIndex == mediaIndex,
                            isMuted: true,
                          );
                        } else {
                          return SizedBox(
                            width: double.infinity,
                            child: Image.asset(media["url"], fit: BoxFit.cover),
                          );
                        }
                      }).toList(),
                    ),
                    if (mediaList.length > 1)
                      Positioned(
                        bottom: 12.0,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: mediaList.asMap().entries.map((entry) {
                            return Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 4.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentIndex == entry.key
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.5),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
              // Event Details
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event["eventName"],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.business, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.event["organizer"],
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.event["date"],
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.event["location"],
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.event["description"],
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
