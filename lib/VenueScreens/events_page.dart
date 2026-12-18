import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/SocialScreens/user_profile_data.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {

final List<Map<String, dynamic>> clubData = [
    {
      "name": "Juliet",
      "category": "Night Club",
      "location": "1 MG Mall, MG Road",
      "rating": "4.5",
      "reviews": "2.4K Reviews",
      "distance": "1.2 km",
      "music": "Afro House • Commercial • Hip Hop",
      "timing": "8:00 PM - 3:30 AM",
      "status": "Open",
      "price": "₹3,000 onwards",
      "age": "21+",
      "offer": "Free Entry Before 10 PM",
      "address": "1 MG Mall, Trinity Circle, MG Road",
      "date": "SAT, 10 OCT",
      "image": "assets/newVenueImages/juliet.jpg",
    },
    {
      "name": "Pangeo",
      "category": "Global Dining",
      "location": "Forum Rex Walk, Brigade Road",
      "rating": "4.2",
      "reviews": "1.1K Reviews",
      "distance": "1.8 km",
      "music": "Global • House • Jazz",
      "timing": "12:00 PM - 12:30 AM",
      "status": "Open",
      "price": "₹4,000 onwards",
      "age": "25+",
      "offer": "Complimentary Valet Parking",
      "address": "Forum Rex Walk, Brigade Road",
      "date": "FRI, 09 OCT",
      "image": "assets/newVenueImages/pangeo.jpg",
    },
    {
      "name": "Bastian Garden City",
      "category": "Restaurant & Bar",
      "location": "St Mark's Road, Ashok Nagar",
      "rating": "4.4",
      "reviews": "1.8K Reviews",
      "distance": "2.0 km",
      "music": "Afro House • Funk • Soul",
      "timing": "12:00 PM - 1:00 AM",
      "status": "Open",
      "price": "₹3,000 onwards",
      "age": "21+",
      "offer": "Happy Hours 4 PM - 7 PM",
      "address": "St Mark's Road, Ashok Nagar",
      "date": "SUN, 11 OCT",
      "image": "assets/newVenueImages/Bastian-Garden-City.jpg",
    },
    {
      "name": "Cavore by Sourberry",
      "category": "Rooftop Lounge",
      "location": "Field Marshal Cariappa Road",
      "rating": "4.6",
      "reviews": "940 Reviews",
      "distance": "2.3 km",
      "music": "House • Disco • Commercial",
      "timing": "12:00 PM - 1:00 AM",
      "status": "Open",
      "price": "₹5,500 onwards",
      "age": "25+",
      "offer": "Closed On Mondays",
      "address": "Field Marshal Cariappa Road, Ashok Nagar",
      "date": "SAT, 10 OCT",
      "image": "assets/newVenueImages/Cavore.jpg",
    },
    {
      "name": "Sunburn Union",
      "category": "Rooftop Bar",
      "location": "Mantri Avenue, Koramangala",
      "rating": "4.3",
      "reviews": "3.2K Reviews",
      "distance": "4.6 km",
      "music": "Bollywood • Punjabi • House",
      "timing": "4:00 PM - 2:00 AM",
      "status": "Open",
      "price": "₹3,500 onwards",
      "age": "21+",
      "offer": "Buy 2 Get 1 on Drinks",
      "address": "Mantri Avenue, Koramangala",
      "date": "FRI, 09 OCT",
      "image": "assets/newVenueImages/Sunburn-Union.jpg",
    },
  ];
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
                child: ListView.builder(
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
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(10),
                                      bottomLeft: Radius.circular(10),
                                    ),
                                    image: DecorationImage(
                                      image: AssetImage(
                                        clubData[index]["image"],
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        final userProfile = mockUserProfiles["advaith.srivatsa"]!;
                                        final eventName = clubData[index]["name"];
                                        final isSaved = userProfile.savedEvents.any((e) => e["name"] == eventName);
                                        
                                        if (isSaved) {
                                          userProfile.savedEvents.removeWhere((e) => e["name"] == eventName);
                                        } else {
                                          userProfile.savedEvents.add({
                                            "name": eventName,
                                            "location": clubData[index]["location"],
                                            "image": clubData[index]["image"],
                                            "date": clubData[index]["date"] ?? "Upcoming",
                                          });
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Builder(
                                        builder: (context) {
                                          final isSaved = mockUserProfiles["advaith.srivatsa"]!.savedEvents.any((e) => e["name"] == clubData[index]["name"]);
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
                                        clubData[index]["name"],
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
                                        clubData[index]["category"],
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
                                              clubData[index]["location"],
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
                                                clubData[index]["rating"],
                                                style: const TextStyle(
                                                  color: Color(0xffB3B3B3),
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ],
                                          ),

                                          Text(
                                            clubData[index]["distance"],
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
