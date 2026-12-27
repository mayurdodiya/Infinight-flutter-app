import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:get/get.dart';
import 'package:login/SocialScreens/user_profile_data.dart';
import 'package:login/Services/api.dart';
import 'package:login/Services/api_client.dart';
import 'package:login/Services/session.dart';
import 'package:login/Utils/app_image.dart';
import 'package:login/Utils/user_avatar.dart';
import 'package:login/Utils/motion.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';

class EditProfilePage extends StatefulWidget {
  final UserProfileModel profile;

  const EditProfilePage({super.key, required this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  File? _pickedImage;
  bool _removeAvatar = false;
  String _avatarUrl = '';

  // Cover (banner) photo: same idea as the avatar - pick, remove, upload on Save.
  File? _pickedCover;
  bool _removeCover = false;
  String _coverUrl = '';
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;
  late TextEditingController _numberController;
  late TextEditingController _occupationController;
  late TextEditingController _companyNameController;
  late TextEditingController _jobRoleController;
  late TextEditingController _jobDesignationController;
  late TextEditingController _annualIncomeController;
  late TextEditingController _locationController;

  List<String> _availableInterests = ["Techno", "House", "Bollywood", "Cocktails"];
  final Set<String> _selectedInterests = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.profile.fullName);
    _avatarUrl = widget.profile.userAvatar;
    _coverUrl = widget.profile.coverImage;
    _emailController = TextEditingController(text: "");
    _dobController = TextEditingController(text: "");
    _numberController = TextEditingController(text: "");
    _occupationController = TextEditingController(text: "");
    _companyNameController = TextEditingController(text: "");
    _jobRoleController = TextEditingController(text: "");
    _jobDesignationController = TextEditingController(text: "");
    _annualIncomeController = TextEditingController(text: "");
    _locationController = TextEditingController(text: "");
    if (Session.user != null) _fillFrom(Session.user!);
    _baseline = _signature();
    _loadRemote();
  }

  /// yyyy-MM-dd (or ISO) from the API -> dd-MM-yyyy for the field.
  String _dobToField(dynamic raw) {
    final s = (raw ?? '').toString();
    if (s.isEmpty) return '';
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(s);
    if (m != null) return '${m.group(3)}-${m.group(2)}-${m.group(1)}';
    return s;
  }

  String _dobToApi(String field) {
    final m = RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4})$').firstMatch(field.trim());
    if (m == null) return field.trim();
    return '${m.group(3)}-${m.group(2)!.padLeft(2, '0')}-${m.group(1)!.padLeft(2, '0')}';
  }

  void _fillFrom(Map<String, dynamic> u) {
    String g(String k) => (u[k] ?? '').toString();
    final name = g('name').isNotEmpty ? g('name') : g('fullName');
    final avatar = g('avatar').isNotEmpty ? g('avatar') : g('userAvatar');
    if (!_removeAvatar) _avatarUrl = avatar;
    if (!_removeCover && g('coverImage').isNotEmpty) _coverUrl = g('coverImage');
    if (name.isNotEmpty) _fullNameController.text = name;
    _emailController.text = g('email');
    _dobController.text = _dobToField(u['dob']);
    _numberController.text = g('phone');
    _occupationController.text = g('occupation');
    _companyNameController.text = g('companyName');
    _jobRoleController.text = g('jobRole');
    _jobDesignationController.text = g('designation');
    _annualIncomeController.text = g('annualIncome');
    _locationController.text = g('location');
    final interests = u['interests'];
    if (interests is List) {
      _selectedInterests
        ..clear()
        ..addAll(interests.map((e) => e.toString()));
      for (final i in _selectedInterests) {
        if (!_availableInterests.contains(i)) _availableInterests = [..._availableInterests, i];
      }
    }
  }

  Future<void> _loadRemote() async {
    try {
      final data = await Api.profile();
      if (!mounted) return;
      final hadEdits = _isDirty; // the user may already have started typing on the cached data
      setState(() => _fillFrom(data));
      if (!hadEdits) _baseline = _signature();
    } catch (_) {}
    try {
      final cfg = await Api.appConfig();
      final list = cfg['interests'];
      if (list is List && list.isNotEmpty && mounted) {
        setState(() {
          final base = list.map((e) => e.toString()).toList();
          for (final i in _selectedInterests) {
            if (!base.contains(i)) base.add(i);
          }
          _availableInterests = base;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _numberController.dispose();
    _occupationController.dispose();
    _companyNameController.dispose();
    _jobRoleController.dispose();
    _jobDesignationController.dispose();
    _annualIncomeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  /// Bottom sheet: gallery / camera / remove current cover photo.
  Future<void> _pickCover() async {
    final hasCover = _pickedCover != null || (_coverUrl.isNotEmpty && !_removeCover);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1B1B1B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: Colors.white),
              title: const Text('Choose from gallery', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: Colors.white),
              title: const Text('Take a photo', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            if (hasCover)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text('Remove cover photo', style: TextStyle(color: Colors.redAccent)),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'remove') {
      setState(() {
        _pickedCover = null;
        _removeCover = true;
      });
      return;
    }
    try {
      final f = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        // Wide banner: resize + compress on the phone before upload.
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (f != null && mounted) {
        // Crop step; cancelling it keeps the current cover.
        final cropped = await _cropCover(f.path);
        if (cropped != null && mounted) {
          setState(() {
            _pickedCover = cropped;
            _removeCover = false;
          });
        }
      }
    } catch (_) {
      Get.snackbar('Cover photo', 'Could not open the photo picker. Check the app permissions and try again.',
          snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    }
  }

  /// Lets the user crop the picked cover photo to the banner shape (wide rectangle, about 16:10 like the
  /// banner on the Profile tab). Returns null when they cancel.
  Future<File?> _cropCover(String path) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: path,
        aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 10),
        maxWidth: 1600,
        maxHeight: 1000,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop cover photo',
            toolbarColor: const Color(0xFF121212),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            activeControlsWidgetColor: const Color(0xFFE5C158),
            cropStyle: CropStyle.rectangle,
            lockAspectRatio: true,
            // Adjust tools: drag to move, pinch to zoom, bottom controls to rotate / straighten.
            hideBottomControls: false,
            showCropGrid: true,
            cropGridColor: Colors.white54,
            cropFrameColor: const Color(0xFFE5C158),
            dimmedLayerColor: Colors.black.withOpacity(0.7),
          ),
        ],
      );
      return cropped == null ? null : File(cropped.path);
    } catch (_) {
      // If the cropper itself fails, fall back to the uncropped photo rather than losing the pick.
      return File(path);
    }
  }

  /// Lets the user crop the picked photo to a square (circle preview). Returns null when they cancel.
  Future<File?> _cropAvatar(String path) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 1080,
        maxHeight: 1080,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop photo',
            toolbarColor: const Color(0xFF121212),
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            activeControlsWidgetColor: const Color(0xFFE5C158),
            cropStyle: CropStyle.circle, // shows a round preview: that is how the photo is displayed
            lockAspectRatio: true,
            // Adjust tools: drag to move, pinch to zoom, and the bottom controls to rotate / straighten.
            hideBottomControls: false,
            showCropGrid: true,
            cropGridColor: Colors.white54,
            cropFrameColor: const Color(0xFFE5C158),
            dimmedLayerColor: Colors.black.withOpacity(0.7),
            initAspectRatio: CropAspectRatioPreset.square,
          ),
        ],
      );
      return cropped == null ? null : File(cropped.path);
    } catch (_) {
      // If the cropper itself fails, fall back to the uncropped photo rather than losing the pick.
      return File(path);
    }
  }

  /// Bottom sheet: gallery / camera / remove current photo.
  Future<void> _pickImage() async {
    final hasPhoto = _pickedImage != null || (_avatarUrl.isNotEmpty && !_removeAvatar);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1B1B1B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: Colors.white),
              title: const Text('Choose from gallery', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: Colors.white),
              title: const Text('Take a photo', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text('Remove photo', style: TextStyle(color: Colors.redAccent)),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'remove') {
      setState(() {
        _pickedImage = null;
        _removeAvatar = true;
      });
      return;
    }
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        // Resize + compress on the phone: a profile photo never needs the full 12MP original.
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (pickedFile != null && mounted) {
        // One photo at a time, then a crop step; cancelling the crop keeps the old photo.
        final cropped = await _cropAvatar(pickedFile.path);
        if (cropped != null && mounted) {
          setState(() {
            _pickedImage = cropped;
            _removeAvatar = false;
          });
        }
      }
    } catch (_) {
      Get.snackbar('Photo', 'Could not open the photo picker. Check the app permissions and try again.',
          snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    }
  }

  Future<void> _saveProfile() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    try {
      final body = <String, dynamic>{
        'email': _emailController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'companyName': _companyNameController.text.trim(),
        'jobRole': _jobRoleController.text.trim(),
        'designation': _jobDesignationController.text.trim(),
        'annualIncome': _annualIncomeController.text.trim(),
        'location': _locationController.text.trim(), // empty = hidden on Home
        'interests': _selectedInterests.toList(),
      };
      // Name and date of birth are optional here: when left blank, the saved ones simply stay as they are.
      if (_fullNameController.text.trim().isNotEmpty) body['name'] = _fullNameController.text.trim();
      if (_dobController.text.trim().isNotEmpty) body['dob'] = _dobToApi(_dobController.text);
      if (_pickedImage != null) {
        body['avatar'] = await Api.uploadMedia(_pickedImage!.path);
      } else if (_removeAvatar) {
        body['avatar'] = '';
      }
      if (_pickedCover != null) {
        body['coverImage'] = await Api.uploadMedia(_pickedCover!.path);
      } else if (_removeCover) {
        body['coverImage'] = '';
      }
      await Api.updateProfile(body);
      Get.back();
      Get.snackbar('Profile', 'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } on ApiException catch (e) {
      Get.snackbar('Profile', e.message,
          snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } catch (_) {
      Get.snackbar('Profile', 'Could not save changes. Please try again.',
          snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ---------------------------------------------------------------- unsaved changes guard
  /// Snapshot of everything the user can change on this screen.
  String _baseline = '';

  String _signature() => [
        _fullNameController.text.trim(),
        _emailController.text.trim(),
        _dobController.text.trim(),
        _occupationController.text.trim(),
        _companyNameController.text.trim(),
        _jobRoleController.text.trim(),
        _jobDesignationController.text.trim(),
        _annualIncomeController.text.trim(),
        _locationController.text.trim(),
        (_selectedInterests.toList()..sort()).join(','),
        _pickedImage?.path ?? '',
        _removeAvatar,
        _pickedCover?.path ?? '',
        _removeCover,
      ].join('\u0001');

  bool get _isDirty => !_saving && _signature() != _baseline;

  /// Back arrow / system back: leave straight away when nothing changed, otherwise ask first.
  Future<void> _onBackPressed() async {
    if (!_isDirty) {
      Get.back();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final discard = await Get.bottomSheet<bool>(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: const Color(0xFFFFA000).withOpacity(0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFA000), size: 30),
                ),
                const SizedBox(height: 16),
                const Text('Discard changes?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                  'You have unsaved changes. If you go back now, they will be lost.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.35),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Get.back(result: false),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(23)),
                          alignment: Alignment.center,
                          child: const Text('Keep editing', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Get.back(result: true),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(23)),
                          alignment: Alignment.center,
                          child: const Text('Discard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (discard == true) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    // canPop is always false so the system back button / gesture goes through the same check as the arrow.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBackPressed();
      },
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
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
        leadingWidth: 58,
        leading: GestureDetector(
          onTap: _onBackPressed,
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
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
                Icons.close,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        title: const Text(
          "Edit profile",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        // actions: [
        //   GestureDetector(
        //     onTap: _saveProfile,
        //     child: Padding(
        //       padding: const EdgeInsets.only(right: 16),
        //       child: Container(
        //         width: 42,
        //         height: 42,
        //         decoration: BoxDecoration(
        //           color: Colors.white.withOpacity(.25),
        //           shape: BoxShape.circle,
        //           border: Border.all(
        //             color: Colors.white24,
        //           ),
        //         ),
        //         child: const Icon(
        //           Icons.check,
        //           color: Colors.white,
        //           size: 22,
        //         ),
        //       ),
        //     ),
        //   )
        // ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Cover photo (the banner at the top of the profile)
            GestureDetector(
              onTap: _pickCover,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_pickedCover != null)
                        Image.file(_pickedCover!, fit: BoxFit.cover)
                      else
                        AppImage(
                          (_removeCover || _coverUrl.isEmpty) ? 'assets/explore/club7.jpg' : _coverUrl,
                          fit: BoxFit.cover,
                        ),
                      Container(color: Colors.black.withOpacity(0.28)),
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.camera_alt, color: Colors.white, size: 15),
                              SizedBox(width: 6),
                              Text('Change cover photo', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).heroEntrance(delay: Motion.staggerStep),
            const SizedBox(height: 16),
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: _pickedImage != null
                        ? CircleAvatar(radius: 40, backgroundImage: FileImage(_pickedImage!))
                        : UserAvatar(
                            radius: 40,
                            src: _removeAvatar ? '' : _avatarUrl,
                            name: _fullNameController.text.isNotEmpty ? _fullNameController.text : widget.profile.username,
                          ),
                  ),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0095F6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ).heroEntrance(delay: Motion.staggerStep),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                          "Full Name",
                          _fullNameController,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null; // optional
                            if (value.trim().length < 3) {
                              return "Full Name must be at least 3 characters";
                            }
                            if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                              return "Only letters and spaces are allowed";
                            }
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Email Address",
                          _emailController,
                          required: true,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Please enter your Email Address";
                            }
                            final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!regex.hasMatch(value.trim())) {
                              return "Enter a valid email address";
                            }
                            return null;
                          },
                        ),
                        _buildDOBField(),
                        _buildPhoneField(),
                        _buildTextField(
                          "Occupation",
                          _occupationController,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null; // optional
                            if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) return "Only letters and spaces are allowed";
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Company Name",
                          _companyNameController,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null; // optional
                            if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) return "Only letters and spaces are allowed";
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Job Role",
                          _jobRoleController,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null; // optional
                            if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) return "Only letters and spaces are allowed";
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Job Designation",
                          _jobDesignationController,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null; // optional
                            if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) return "Only letters and spaces are allowed";
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Annual Income",
                          _annualIncomeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(8),
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return null; // optional
                            final regex = RegExp(r'^[0-9]+$');
                            if (!regex.hasMatch(value.trim())) {
                              return "Enter a valid income amount";
                            }
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Location (optional)",
                          _locationController,
                          inputFormatters: [LengthLimitingTextInputFormatter(60)],
                          validator: (_) => null,
                        ),
                        const SizedBox(height: 2),
                        _buildInterestsSection(),
                        const SizedBox(height: 30),
                        GestureDetector(
                          onTap: _saveProfile,
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xffF9F9F9),
                                  Color(0xff7A7B7F),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            alignment: Alignment.center,
                            child: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
                                  )
                                : const Text(
                                    "Save Changes",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ).heroEntrance(delay: Motion.staggerStep * 2),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ));
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              children: [
                if (required) const TextSpan(text: ' *', style: TextStyle(color: Color(0xFFE5C158))),
              ],
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Enter your $label',
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.white,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
            ),
            validator: validator ?? (value) {
              if (value == null || value.trim().isEmpty) {
                return "Please enter your $label";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDOBField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              "Date of Birth",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextFormField(
            controller: _dobController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              EditProfileDateInputFormatter(),
            ],
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'DD-MM-YYYY',
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today, color: Colors.white54),
                onPressed: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(const Duration(days: 1)),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now().subtract(const Duration(days: 1)),
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Colors.white,
                            onPrimary: Colors.black,
                            surface: Color(0xFF1E1E1E),
                            onSurface: Colors.white,
                          ),
                          dialogBackgroundColor: const Color(0xFF1E1E1E),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (pickedDate != null) {
                    String formattedDate = "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
                    _dobController.text = formattedDate;
                  }
                },
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.white,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null; // optional
              final regex = RegExp(
                r'^(0[1-9]|[12][0-9]|3[01])-(0[1-9]|1[0-2])-\d{4}$',
              );
              if (!regex.hasMatch(value.trim())) {
                return "Enter valid date (DD-MM-YYYY)";
              }
              
              try {
                final parts = value.split('-');
                final day = int.parse(parts[0]);
                final month = int.parse(parts[1]);
                final year = int.parse(parts[2]);
                final enteredDate = DateTime(year, month, day);
                final today = DateTime.now();
                
                if (!enteredDate.isBefore(DateTime(today.year, today.month, today.day))) {
                  return "Date of birth must be in the past";
                }
              } catch (e) {
                return "Enter valid date (DD-MM-YYYY)";
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              "Your number *",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IntlPhoneField(
            controller: _numberController,
            readOnly: true,
            validator: (_) => _numberController.text.trim().isEmpty ? 'Mobile number is required' : null,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            dropdownTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
            dropdownIcon: const Icon(Icons.arrow_drop_down, color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter your number',
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
              filled: true,
              counterText: "",
              fillColor: Colors.white.withOpacity(0.05),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.white,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
            ),
            initialCountryCode: 'IN',
            pickerDialogStyle: PickerDialogStyle(
              backgroundColor: const Color(0xFF1E1E1E),
              countryCodeStyle: const TextStyle(color: Colors.white),
              countryNameStyle: const TextStyle(color: Colors.white),
              searchFieldCursorColor: Colors.white,
              searchFieldInputDecoration: InputDecoration(
                hintText: 'Search country',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                suffixIcon: const Icon(Icons.search, color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestsSection() {
    return FormField<Set<String>>(
      initialValue: _selectedInterests,
      validator: (value) {
        return null; // interests are optional
      },
      builder: (FormFieldState<Set<String>> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                "Interests",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _availableInterests.map((interest) {
                  final isSelected = _selectedInterests.contains(interest);
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedInterests.remove(interest);
                          } else {
                            _selectedInterests.add(interest);
                          }
                          state.didChange(_selectedInterests);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? null : Colors.white.withOpacity(0.05),
                          gradient: isSelected
                              ? const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xffF9F9F9),
                                    Color(0xff7A7B7F),
                                  ],
                                )
                              : null,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          interest,
                          style: TextStyle(
                            color: isSelected ? Colors.black87 : Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 10, top: 8),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              )
          ],
        );
      },
    );
  }

  Widget _buildActionItem(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InkWell(
          onTap: () {},
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF0095F6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class EditProfileDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 8) {
      digits = digits.substring(0, 8);
    }
    String formatted = '';
    for (int i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '-';
      }
      formatted += digits[i];
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
