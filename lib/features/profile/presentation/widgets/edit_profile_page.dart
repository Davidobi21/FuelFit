import 'package:flutter/material.dart';
import 'package:opennutritracker/core/services/profile_service.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class EditProfilePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String username;
  final int? avatarColor;
  final String? profilePictureUrl;

  const EditProfilePage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.username,
    this.avatarColor,
    this.profilePictureUrl,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final ProfileService _profileService = ProfileService();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  String? _uploadedImageUrl;
  bool _isUploading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.firstName);
    _lastNameController = TextEditingController(text: widget.lastName);
    _uploadedImageUrl = widget.profilePictureUrl;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _handleUploadPhoto() async {
    setState(() {
      _isUploading = true;
    });

    try {
      final imageUrl = await _profileService.pickAndUploadProfilePicture();
      if (imageUrl != null) {
        setState(() {
          _uploadedImageUrl = imageUrl;
          _isUploading = false;
        });
      } else {
        setState(() {
          _isUploading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading photo: $e')),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_firstNameController.text.isEmpty || _lastNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both first and last name')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _profileService.saveProfile(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        username: widget.username, // Username cannot be changed
        avatarColor: widget.avatarColor,
        profilePictureUrl: _uploadedImageUrl,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // Custom AppBar with X button at top, title and Save button lower
          Container(
            color: bgColor,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  // X button row
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.close, color: textColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  // Title and Save button row (with padding to move down)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text(
                            'Edit Profile',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          child: _isSaving
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  'Save',
                                  style: TextStyle(
                                    color: isDark
                                        ? Color(0xFF69FF89)
                                        : Colors.blue,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                const SizedBox(height: 30),
                // Profile Photo Section
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.avatarColor != null
                              ? Color(widget.avatarColor!)
                              : Colors.grey,
                          image: _uploadedImageUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(_uploadedImageUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: _uploadedImageUrl == null
                            ? Center(
                                child: Text(
                                  '${widget.firstName[0]}${widget.lastName[0]}'
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _isUploading ? null : _handleUploadPhoto,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? Color(0xFF69FF89) : Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: bgColor,
                                width: 3,
                              ),
                            ),
                            child: _isUploading
                                ? Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    Icons.camera_alt,
                                    size: 20,
                                    color: isDark
                                        ? Color(0xFF1A1C19)
                                        : Colors.white,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                context.responsive.heightBox(32, min: 28, max: 36),

                // First Name Field
                Text(
                  'First Name',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                context.responsive.heightBox(8, min: 6, max: 9),
                TextField(
                  controller: _firstNameController,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 14)),
                      borderSide: BorderSide(
                          color:
                              isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 14)),
                      borderSide: BorderSide(
                          color:
                              isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 14)),
                      borderSide: BorderSide(
                          color: isDark ? Color(0xFF69FF89) : Colors.blue,
                          width: 2),
                    ),
                    contentPadding:
                        context.responsive.paddingAll(16, min: 12, max: 18),
                  ),
                ),

                context.responsive.heightBox(24, min: 20, max: 27),

                // Last Name Field
                Text(
                  'Last Name',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                context.responsive.heightBox(8, min: 6, max: 9),
                TextField(
                  controller: _lastNameController,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 14)),
                      borderSide: BorderSide(
                          color:
                              isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 14)),
                      borderSide: BorderSide(
                          color:
                              isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(12, min: 10, max: 14)),
                      borderSide: BorderSide(
                          color: isDark ? Color(0xFF69FF89) : Colors.blue,
                          width: 2),
                    ),
                    contentPadding:
                        context.responsive.paddingAll(16, min: 12, max: 18),
                  ),
                ),

                context.responsive.heightBox(24, min: 20, max: 27),

                // Username Field (Read-only)
                Text(
                  'Username',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                context.responsive.heightBox(8, min: 6, max: 9),
                Container(
                  padding: context.responsive.paddingAll(16, min: 12, max: 18),
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF1A1C19) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(
                        context.responsive.radius(12, min: 10, max: 14)),
                    border: Border.all(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '@${widget.username}',
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(16, min: 12, max: 18),
                          fontWeight: FontWeight.w600,
                          color: isDark ? Color(0xFF8B9389) : Colors.grey[600],
                        ),
                      ),
                      Spacer(),
                      Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: isDark ? Color(0xFF8B9389) : Colors.grey[400],
                      ),
                    ],
                  ),
                ),

                context.responsive.heightBox(12, min: 9, max: 13),

                Text(
                  'Username cannot be changed once set',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(12, min: 9, max: 14),
                    color: isDark ? Color(0xFF8B9389) : Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
