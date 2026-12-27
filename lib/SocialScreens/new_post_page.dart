import 'dart:ui';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:login/Services/api.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/motion.dart';
import 'package:login/Utils/profile_refresh.dart';

class NewPostPage extends StatefulWidget {
  const NewPostPage({super.key});

  @override
  State<NewPostPage> createState() => _NewPostPageState();
}

class _NewPostPageState extends State<NewPostPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _captionController = TextEditingController();
  final FocusNode _captionFocusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();
  List<XFile> _mediaList = [];

  Map<String, dynamic>? _selectedVenue;
  List<Map<String, dynamic>> _venues = [];
  bool _posting = false;
  String _progress = '';

  @override
  void initState() {
    super.initState();
    _loadVenues();
  }

  Future<void> _loadVenues() async {
    try {
      final rows = await Api.venues(limit: 100);
      if (!mounted) return;
      setState(() {
        _venues = rows.map((v) {
          final images = (v['images'] as List? ?? v['imageUrls'] as List? ?? const [])
              .map((e) => e.toString())
              .toList();
          return <String, dynamic>{
            "id": (v['id'] ?? v['_id'] ?? '').toString(),
            "venueName": (v['name'] ?? '').toString(),
            "location": (v['location'] ?? v['address'] ?? '').toString(),
            "images": images,
          };
        }).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showApiError(e, 'Could not load venues');
    }
  }

  bool _isVideoPath(String path) {
    final p = path.toLowerCase();
    return p.endsWith('.mp4') || p.endsWith('.mov') || p.endsWith('.m4v') || p.endsWith('.avi') || p.endsWith('.mkv') || p.endsWith('.webm');
  }

  Future<void> _submitPost() async {
    if (_posting) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _posting = true;
      _progress = '';
    });
    try {
      final media = <Map<String, dynamic>>[];
      for (var i = 0; i < _mediaList.length; i++) {
        final file = _mediaList[i];
        if (mounted) setState(() => _progress = 'Uploading ${i + 1} of ${_mediaList.length}…');
        final url = await Api.uploadMedia(file.path);
        media.add({'type': _isVideoPath(file.path) ? 'video' : 'image', 'url': url});
      }
      if (mounted) setState(() => _progress = 'Publishing…');
      final venueId = _selectedVenue == null ? null : _selectedVenue!['id']?.toString();
      await Api.createPost(
        description: _captionController.text.trim(),
        captionHighlight: '',
        media: media,
        venueId: (venueId == null || venueId.isEmpty) ? null : venueId,
      );
      ProfileRefresh.bump(); // the Profile tab reloads so the new post is there when the user opens it
      if (!mounted) return;
      Get.back();
      Get.snackbar(
        'Posted',
        'Your post is live',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _posting = false;
      });
      showApiError(e, 'Could not publish post');
    }
  }

  Widget _buildVenueCard(Map<String, dynamic> venue) {
    final images = venue['images'] as List? ?? const [];
    final String? cover = images.isNotEmpty ? images.first.toString() : null;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              image: appImageProvider(cover),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                venue['venueName'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                venue['location'],
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickMedia({required bool isVideo}) async {
    if (_mediaList.length >= 6) {
      Get.snackbar('Limit Reached', 'You can only select up to 6 media items.',
          colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      return;
    }
    
    try {
      if (isVideo) {
        final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
        if (video != null) {
          setState(() {
            _mediaList.add(video);
          });
        }
      } else {
        // Resize + compress on the phone so 6 photos upload in seconds, not minutes.
        final List<XFile> images = await _picker.pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 85,
        );
        if (images.isNotEmpty) {
          setState(() {
            int availableSlots = 6 - _mediaList.length;
            _mediaList.addAll(images.take(availableSlots));
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking media: $e');
      Get.snackbar('Media', 'Could not open your gallery. Check the app permissions and try again.',
          colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _removeMedia(int index) {
    setState(() {
      _mediaList.removeAt(index);
    });
  }

  @override
  void dispose() {
    _captionController.dispose();
    _captionFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage("assets/bg2.jpeg"), fit: BoxFit.cover)
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TapScale(
              onTap: () {
                Get.back();
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.25),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white24,
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          centerTitle: true,
          title: Text("New Post",style: TextStyle(color: Colors.white,fontSize: 16,fontWeight: FontWeight.bold),),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickMedia(isVideo: false),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05), // Translucent effect
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2), // Subtle border
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadiusGeometry.circular(10),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset("assets/post/picture.svg",fit: BoxFit.cover,height: Get.width/15,width: Get.width/15,),
                                    SizedBox(height: Get.width/50,),
                                    Text("PHOTOS",style: TextStyle(color: Color(0xffB3B3B3),fontSize: 10),)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: Get.width/30,),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickMedia(isVideo: true),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05), // Translucent effect
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2), // Subtle border
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadiusGeometry.circular(10),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset("assets/post/video.svg",fit: BoxFit.cover,height: Get.width/15,width: Get.width/15,),
                                    SizedBox(height: Get.width/50,),
                                    Text("VIDEO",style: TextStyle(color: Color(0xffB3B3B3),fontSize: 10),)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: Get.width/30,),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          _captionFocusNode.requestFocus();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05), // Translucent effect
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2), // Subtle border
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadiusGeometry.circular(10),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset("assets/post/text.svg",fit: BoxFit.cover,height: Get.width/15,width: Get.width/15,),
                                    SizedBox(height: Get.width/50,),
                                    Text("TEXT",style: TextStyle(color: Color(0xffB3B3B3),fontSize: 10),)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ).entrance(index: 0),
                SizedBox(height: Get.width/20,),
                Text("Up to 6 photos/videos",style: TextStyle(color: Color(0xffB3B3B3),fontSize: 12),).entrance(index: 1),
                SizedBox(height: Get.width/20,),
                if (_mediaList.isNotEmpty) ...[
                  Wrap(
                    spacing: Get.width/30,
                    runSpacing: Get.width/30,
                    children: [
                      for (int i = 0; i < _mediaList.length; i++)
                        Container(
                          width: (Get.width - 16 - (Get.width/30)*2) / 3, // 3 columns
                          height: (Get.width - 16 - (Get.width/30)*2) / 3,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (!_isVideoPath(_mediaList[i].path))
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    File(_mediaList[i].path),
                                    fit: BoxFit.cover,
                                  ),
                                )
                              else
                                Center(
                                  child: Icon(Icons.videocam, color: Colors.white, size: 40),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: GestureDetector(
                                    onTap: () => _removeMedia(i),
                                    child: Container(
                                      width: Get.width/15,
                                      height: Get.width/15,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.05), // Translucent effect
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.2), // Subtle border
                                          width: 1,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadiusGeometry.circular(20),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                          child: Center(
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_mediaList.length < 6)
                        GestureDetector(
                          onTap: () => _pickMedia(isVideo: false),
                          child: Container(
                            width: (Get.width - 16 - (Get.width/30)*2) / 3,
                            height: (Get.width - 16 - (Get.width/30)*2) / 3,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadiusGeometry.circular(10),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadiusGeometry.circular(10),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Center(
                                  child: SvgPicture.asset("assets/post/picture.svg",fit: BoxFit.cover,height: Get.width/15,width: Get.width/15,),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ).entrance(index: 2),
                  SizedBox(height: Get.width/20,),
                ],
                Text("${_mediaList.length}/6 selected",style: TextStyle(color: Color(0xffB3B3B3),fontSize: 12),),
                SizedBox(height: Get.width/30,),
                DropdownButtonFormField<Map<String, dynamic>>(
                  value: _selectedVenue,
                  hint: const Text('Tag a venue (optional)', style: TextStyle(color: Colors.white54, fontSize: 14)),
                  dropdownColor: const Color(0xff222222),
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                  isExpanded: true,
                  isDense: false,
                  itemHeight: 70,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.red,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.red,
                      ),
                    ),
                  ),
                  items: _venues.map((Map<String, dynamic> venue) {
                    return DropdownMenuItem<Map<String, dynamic>>(
                      value: venue,
                      child: _buildVenueCard(venue),
                    );
                  }).toList(),
                  selectedItemBuilder: (BuildContext context) {
                    return _venues.map<Widget>((Map<String, dynamic> venue) {
                      return _buildVenueCard(venue);
                    }).toList();
                  },
                  onChanged: (Map<String, dynamic>? newValue) {
                    setState(() {
                      _selectedVenue = newValue;
                    });
                  },
                ),
                SizedBox(height: Get.width/30,),
                TextFormField(
                  controller: _captionController,
                  focusNode: _captionFocusNode,
                  maxLines: 3,
                  maxLength: 120,
                  keyboardType: TextInputType.text,
                  style: const TextStyle(color: Colors.white,fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Say something about your night...',
                    hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    contentPadding:  EdgeInsets.only(
                      right: 10,
                      left: 10,
                      top: 5,
                      bottom: 5
                    ),
                    counterStyle: TextStyle(color: Color(0xffB3B3B3),fontSize: 10),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:  BorderSide(
                        color: Colors.red,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:  BorderSide(
                        color: Colors.red,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:  BorderSide(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  ),
                  validator: (value) {
                    // A caption is only required for text-only posts.
                    if (_mediaList.isEmpty && (value == null || value.trim().isEmpty)) {
                      return "Add a photo, a video or a caption";
                    }
                    return null;
                  },
                ),
                SizedBox(height: Get.width/20,),
                TapScale(
                  onTap: _submitPost,
                  child: Container(
                    width: double.infinity,
                    height: Get.width/9,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xffF9F9F9),
                          Color(0xff7A7B7F),
                        ],
                      ), // Light, slightly opaque background
                      borderRadius: BorderRadius.circular(30),
                    ),
                    alignment: Alignment.center,
                    child: _posting
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2),
                              ),
                              if (_progress.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Text(_progress, style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ],
                          )
                        : const Text(
                            'PUBLISH POST',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ).entrance(index: 3),
              ],
            ),
          ),
        ),
      ),)
    );
  }
}
