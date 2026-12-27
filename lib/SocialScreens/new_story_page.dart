import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:login/Services/api.dart';
import 'package:login/SocialScreens/social_helpers.dart';
import 'package:login/Utils/motion.dart';

/// Add a story (24h status): pick or take a photo, preview it full screen, share.
/// Pops with `true` when a story was added.
class NewStoryPage extends StatefulWidget {
  const NewStoryPage({super.key});

  @override
  State<NewStoryPage> createState() => _NewStoryPageState();
}

class _NewStoryPageState extends State<NewStoryPage> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _caption = TextEditingController();
  XFile? _photo;
  bool _sharing = false;
  String _progress = '';

  @override
  void initState() {
    super.initState();
    // Open straight into the gallery so adding a story is one tap (like Instagram).
    WidgetsBinding.instance.addPostFrameCallback((_) => _pick(ImageSource.gallery, closeIfNone: true));
  }

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source, {bool closeIfNone = false}) async {
    try {
      final x = await _picker.pickImage(source: source, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      if (!mounted) return;
      if (x != null) {
        setState(() => _photo = x);
      } else if (closeIfNone && _photo == null) {
        Get.back();
      }
    } catch (_) {
      if (!mounted) return;
      Get.snackbar('Story', 'Could not open your ${source == ImageSource.camera ? 'camera' : 'gallery'}. Check the app permissions and try again.',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white);
      if (_photo == null) Get.back();
    }
  }

  Future<void> _share() async {
    final photo = _photo;
    if (photo == null || _sharing) return;
    setState(() {
      _sharing = true;
      _progress = 'Uploading…';
    });
    try {
      final url = await Api.uploadMedia(photo.path);
      if (mounted) setState(() => _progress = 'Adding to your story…');
      await Api.createStory(url, caption: _caption.text.trim());
      if (!mounted) return;
      Get.back(result: true);
      Get.snackbar('Story added', 'It stays for 24 hours.',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white, margin: const EdgeInsets.all(10));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sharing = false);
      showApiError(e, 'Could not add story');
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: photo == null
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Stack(
              fit: StackFit.expand,
              children: [
                Image.file(File(photo.path), fit: BoxFit.cover),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black87],
                      stops: [0, 0.2, 0.65, 1],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _sharing ? null : () => Get.back(),
                              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                            ),
                            const Spacer(),
                            _roundAction(Icons.photo_library_outlined, 'Gallery', () => _pick(ImageSource.gallery)),
                            const SizedBox(width: 8),
                            _roundAction(Icons.photo_camera_outlined, 'Camera', () => _pick(ImageSource.camera)),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: TextField(
                          controller: _caption,
                          enabled: !_sharing,
                          maxLength: 200,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'Add a caption…',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.12),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: TapScale(
                          onTap: _sharing ? null : _share,
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0095F6).withOpacity(_sharing ? 0.7 : 1),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            alignment: Alignment.center,
                            child: _sharing
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)),
                                      const SizedBox(width: 10),
                                      Text(_progress, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    ],
                                  )
                                : const Text('Share to your story', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _roundAction(IconData icon, String tip, VoidCallback onTap) {
    return Tooltip(
      message: tip,
      child: GestureDetector(
        onTap: _sharing ? null : onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
