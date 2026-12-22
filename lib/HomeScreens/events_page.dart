import 'dart:ui';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/social_page.dart'; // for FeedVideoPlayer
import 'package:login/HomeScreens/event_data_page.dart';
import '../Services/api.dart';
import '../Utils/app_image.dart';
import '../Utils/pinch_zoom.dart';
import '../Utils/club_data.dart';
import '../Utils/motion.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  /// Upcoming events served by the backend.
  List<Map<String, dynamic>> events = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await Api.events();
      if (!mounted) return;
      setState(() {
        events = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar('Events', apiErr(e));
    }
  }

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
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : events.isEmpty
                ? const Center(
                    child: Text(
                      'No upcoming events',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12.0, vertical: 8.0),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 25.0),
                        child: GestureDetector(
                          onTap: () => openEventPage(event),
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


  /// Media of a backend event; falls back to its single poster image.
  List<Map<String, dynamic>> _mediaOf(Map<String, dynamic> e) {
    final m = dlist(e["mediaList"]);
    if (m.isNotEmpty) return m;
    final img = dstr(e["image"]);
    return img.isEmpty ? <Map<String, dynamic>>[] : [{"type": "image", "url": img}];
  }
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> mediaList = _mediaOf(widget.event);
    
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
                            child: PinchZoom(child: AppImage(media["url"] as String?, fit: BoxFit.cover)),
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
                      dstr(widget.event["eventName"], dstr(widget.event["name"])),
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
                          dstr(widget.event["organizer"]),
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
                          dstr(widget.event["dateTimeLabel"], dstr(widget.event["dateLabel"])),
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
                          dstr(widget.event["location"]),
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      dstr(widget.event["description"]),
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
