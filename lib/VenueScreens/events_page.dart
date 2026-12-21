import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/Services/api.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/club_data.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {

  /// Venues from the backend (replaces the old hard-coded list).
  List<Map<String, dynamic>> clubData = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await Api.venues();
      if (!mounted) return;
      setState(() {
        clubData = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar('Venues', apiErr(e));
    }
  }

  Future<void> _toggleSaved(int index) async {
    final item = clubData[index];
    final was = item['wishlisted'] == true;
    setState(() => item['wishlisted'] = !was);
    try {
      final res = await Api.toggleWishlist('venue', dstr(item['id']));
      if (!mounted) return;
      setState(() => item['wishlisted'] = res['wishlisted'] == true);
    } catch (e) {
      if (!mounted) return;
      setState(() => item['wishlisted'] = was);
      Get.snackbar('Venues', apiErr(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return  Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg2.jpeg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: Material(
            color: Colors.transparent,
            child: TapScale(
              onTap: () {
                Get.back();
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                    width: Get.width/9,
                    height: Get.width/9,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05), // Translucent effect
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2), // Subtle border
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Icon(Icons.arrow_back,color: Colors.white,size: 20,)))),
              ),
            ),
          ),
          title: Text("Events",style: TextStyle(color: Colors.white,fontSize: 16,fontWeight: FontWeight.bold),),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : clubData.isEmpty
                        ? const Center(child: Text("No venues yet", style: TextStyle(color: Colors.white54)))
                        : ListView.builder(
                  itemCount: clubData.length,
                  itemBuilder: (context, index) {
                    return Container(
                      height: Get.width * 0.45,
                      margin: const EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [

                          // IMAGE
                          Expanded(
                            flex: 4,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                    bottomLeft: Radius.circular(10),
                                  ),
                                  child: AppImage(
                                    dstr(clubData[index]["image"]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: () => _toggleSaved(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Builder(
                                        builder: (context) {
                                          final isSaved = clubData[index]["wishlisted"] == true;
                                          return Icon(
                                            isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                            color: isSaved ? const Color(0xffFF3B30) : Colors.white,
                                            size: 16,
                                          );
                                        }
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // DETAILS
                          Expanded(
                            flex: 5,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(10),
                                bottomRight: Radius.circular(10),
                              ),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 10,
                                  sigmaY: 10,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  color: Colors.black.withOpacity(0.5),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [

                                      // NAME
                                      Text(
                                        dstr(clubData[index]["name"]),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      // CATEGORY
                                      Text(
                                        dstr(clubData[index]["venueType"]),
                                        style: const TextStyle(
                                          color: Color(0xff75BBEF),
                                          fontSize: 10,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      // LOCATION
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            color: Color(0xffB3B3B3),
                                            size: 12,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              dstr(clubData[index]["location"]),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Color(0xffB3B3B3),
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 8),

                                      // RATING + DISTANCE
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                color: Color(0xffFFC300),
                                                size: 11,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                dstr(clubData[index]["rating"]),
                                                style: const TextStyle(
                                                  color: Color(0xffB3B3B3),
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ],
                                          ),

                                          Text(
                                            dstr(clubData[index]["distance"]),
                                            style: const TextStyle(
                                              color: Color(0xffB3B3B3),
                                              fontSize: 10,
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
                        ],
                      ),
                    ).entrance(index: index % 6);
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
