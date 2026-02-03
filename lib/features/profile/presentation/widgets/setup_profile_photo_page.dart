import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/core/services/profile_service.dart';

// Step 1: Confirm Name (First/Last)
class ConfirmNamePage extends StatefulWidget {
  const ConfirmNamePage({super.key});

  @override
  State<ConfirmNamePage> createState() => _ConfirmNamePageState();
}

class _ConfirmNamePageState extends State<ConfirmNamePage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cardColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: textColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              context.responsive.heightBox(48, min: 44, max: 52),

              // Title
              Text(
                'Confirm your name',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(36, min: 27, max: 41),
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),

              context.responsive.heightBox(12, min: 9, max: 13),

              // Subtitle
              Text(
                'This is the name others will see in groups.',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                  color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                ),
              ),

              context.responsive.heightBox(48, min: 44, max: 52),

              // First Name field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'First Name',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 10, max: 16),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  context.responsive.heightBox(8, min: 6, max: 9),
                  TextField(
                    controller: _firstNameController,
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(20, min: 15, max: 23),
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                    decoration: InputDecoration(
                      hintText: 'David',
                      hintStyle: TextStyle(
                          color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400]),
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                            color:
                                isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                            color:
                                isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                            color: isDark ? Color(0xFF69FF89) : Colors.black,
                            width: 2),
                      ),
                      contentPadding:
                          context.responsive.paddingAll(20, min: 15, max: 23),
                    ),
                  ),
                ],
              ),

              context.responsive.heightBox(24, min: 20, max: 27),

              // Last Name field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last Name',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 10, max: 16),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  context.responsive.heightBox(8, min: 6, max: 9),
                  TextField(
                    controller: _lastNameController,
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(20, min: 15, max: 23),
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Obiorah',
                      hintStyle: TextStyle(
                          color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400]),
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                            color:
                                isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                            color:
                                isDark ? Color(0xFF69FF89) : Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                            color: isDark ? Color(0xFF69FF89) : Colors.black,
                            width: 2),
                      ),
                      contentPadding:
                          context.responsive.paddingAll(20, min: 15, max: 23),
                    ),
                  ),
                ],
              ),

              Spacer(),

              // Continue button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_firstNameController.text.isNotEmpty &&
                        _lastNameController.text.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CreateUsernamePage(
                            firstName: _firstNameController.text,
                            lastName: _lastNameController.text,
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                    foregroundColor: isDark ? Color(0xFF1A1C19) : Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(32, min: 30, max: 34)),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Step 2: Create Username
class CreateUsernamePage extends StatefulWidget {
  final String firstName;
  final String lastName;

  const CreateUsernamePage({
    super.key,
    required this.firstName,
    required this.lastName,
  });

  @override
  State<CreateUsernamePage> createState() => _CreateUsernamePageState();
}

class _CreateUsernamePageState extends State<CreateUsernamePage> {
  final TextEditingController _usernameController = TextEditingController();
  final ProfileService _profileService = ProfileService();
  bool _isAvailable = true;
  bool _isChecking = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _checkUsernameAvailability(String username) async {
    if (username.length < 3) {
      setState(() {
        _isAvailable = false;
        _isChecking = false;
      });
      return;
    }

    setState(() {
      _isChecking = true;
    });

    try {
      final available = await _profileService.isUsernameAvailable(username);
      setState(() {
        _isAvailable = available;
        _isChecking = false;
      });
    } catch (e) {
      // If there's an error, assume it's available (fallback)
      setState(() {
        _isAvailable = true;
        _isChecking = false;
      });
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cardColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: textColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              context.responsive.heightBox(48, min: 44, max: 52),

              // Title
              Text(
                'Create a username',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(36, min: 27, max: 41),
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),

              context.responsive.heightBox(12, min: 9, max: 13),

              // Subtitle
              Text(
                'This helps others find you in groups',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                  color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                ),
              ),

              context.responsive.heightBox(48, min: 44, max: 52),

              // Username field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Username',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 10, max: 16),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  context.responsive.heightBox(8, min: 6, max: 9),
                  TextField(
                    controller: _usernameController,
                    onChanged: _checkUsernameAvailability,
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(20, min: 15, max: 23),
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                    decoration: InputDecoration(
                      hintText: 'davidobi',
                      hintStyle: TextStyle(
                          color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400]),
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                          color: _isAvailable
                              ? (isDark ? Color(0xFF69FF89) : Colors.grey[300]!)
                              : Colors.red,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                          color: _isAvailable
                              ? (isDark ? Color(0xFF69FF89) : Colors.grey[300]!)
                              : Colors.red,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(16, min: 14, max: 17)),
                        borderSide: BorderSide(
                          color: _isAvailable
                              ? (isDark ? Color(0xFF69FF89) : Colors.black)
                              : Colors.red,
                          width: 2,
                        ),
                      ),
                      contentPadding:
                          context.responsive.paddingAll(20, min: 15, max: 23),
                    ),
                  ),
                  if (_usernameController.text.isNotEmpty) ...[
                    context.responsive.heightBox(8, min: 6, max: 9),
                    Row(
                      children: [
                        Icon(
                          _isAvailable ? Icons.check_circle : Icons.error,
                          color: _isAvailable ? Colors.green : Colors.red,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          _isAvailable
                              ? 'This username is available'
                              : 'This username is taken',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(14, min: 10, max: 16),
                            color: _isAvailable ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              Spacer(),

              // Continue button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _usernameController.text.isNotEmpty && _isAvailable
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SetupProfilePhotoPage(
                                firstName: widget.firstName,
                                lastName: widget.lastName,
                                username: _usernameController.text,
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                    foregroundColor: isDark ? Color(0xFF1A1C19) : Colors.white,
                    disabledBackgroundColor:
                        isDark ? Color(0xFF3A3D3A) : Colors.grey[300],
                    padding: EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(32, min: 30, max: 34)),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Step 3: Setup Profile Photo
class SetupProfilePhotoPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String username;

  const SetupProfilePhotoPage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.username,
  });

  @override
  State<SetupProfilePhotoPage> createState() => _SetupProfilePhotoPageState();
}

class _SetupProfilePhotoPageState extends State<SetupProfilePhotoPage> {
  final ProfileService _profileService = ProfileService();
  int _selectedColorIndex = 5; // Default to blue gradient
  String? _uploadedImageUrl;
  bool _isUploading = false;

  final List<dynamic> _avatarColors = [
    Color(0xFFFF8A65), // Orange
    Color(0xFFEC407A), // Pink
    LinearGradient(
        colors: [Color(0xFFE91E63), Color(0xFFF48FB1)]), // Pink gradient
    Color(0xFFFFB74D), // Yellow
    Color(0xFFEF5350), // Red
    LinearGradient(colors: [
      Color(0xFF5C6BC0),
      Color(0xFF9FA8DA)
    ]), // Blue gradient (default)
    LinearGradient(
        colors: [Color(0xFF26C6DA), Color(0xFF80DEEA)]), // Cyan gradient
    Color(0xFF66BB6A), // Green
    LinearGradient(
        colors: [Color(0xFFAB47BC), Color(0xFFCE93D8)]), // Purple gradient
    Color(0xFF8D6E63), // Brown
    LinearGradient(
        colors: [Color(0xFFFF7043), Color(0xFFFFAB91)]), // Orange gradient
    Color(0xFF42A5F5), // Light Blue
    LinearGradient(
        colors: [Color(0xFFFFA726), Color(0xFFFFD54F)]), // Amber gradient
    Color(0xFF78909C), // Blue Grey
    LinearGradient(
        colors: [Color(0xFF66BB6A), Color(0xFFA5D6A7)]), // Green gradient
  ];

  Color _getColorValue(dynamic colorOrGradient) {
    if (colorOrGradient is Color) {
      return colorOrGradient;
    } else if (colorOrGradient is LinearGradient) {
      return colorOrGradient.colors.first;
    }
    return Colors.grey;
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
    try {
      // Save profile data to both local and cloud
      // Only save avatar color if no photo was uploaded
      await _profileService.saveProfile(
        firstName: widget.firstName,
        lastName: widget.lastName,
        username: widget.username,
        avatarColor: _uploadedImageUrl == null
            ? _getColorValue(_avatarColors[_selectedColorIndex]).value
            : null,
        profilePictureUrl: _uploadedImageUrl,
      );

      if (mounted) {
        // Pop back to profile page
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cardColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: textColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              context.responsive.heightBox(48, min: 44, max: 52),

              // Title
              Text(
                'Add a profile photo',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(36, min: 27, max: 41),
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),

              context.responsive.heightBox(12, min: 9, max: 13),

              // Subtitle
              Text(
                'Your profile photo helps others recognize you\nin groups',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                  color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  height: 1.5,
                ),
              ),

              context.responsive.heightBox(48, min: 44, max: 52),

              // Show uploaded photo preview if available
              if (_uploadedImageUrl != null) ...[
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Color(0xFF69FF89) : Colors.green,
                            width: 3,
                          ),
                          image: DecorationImage(
                            image: NetworkImage(_uploadedImageUrl!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _handleUploadPhoto,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isDark ? Color(0xFF69FF89) : Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: bgColor,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.edit,
                              size: 18,
                              color: isDark ? Color(0xFF1A1C19) : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                Center(
                  child: Text(
                    'Tap the edit icon to change photo',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 10, max: 16),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                  ),
                ),
                context.responsive.heightBox(32, min: 28, max: 36),
              ],

              // Avatar color selector with fade edges (hide if photo uploaded)
              if (_uploadedImageUrl == null)
                SizedBox(
                  height: 90,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          bgColor,
                          Colors.transparent,
                          Colors.transparent,
                          bgColor,
                        ],
                        stops: [0.0, 0.05, 0.95, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstOut,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _avatarColors.length,
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      itemBuilder: (context, index) {
                        final isSelected = _selectedColorIndex == index;
                        final colorOrGradient = _avatarColors[index];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColorIndex = index;
                            });
                          },
                          child: Container(
                            width: 70,
                            height: 70,
                            margin: EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: colorOrGradient is Color
                                  ? colorOrGradient
                                  : null,
                              gradient: colorOrGradient is LinearGradient
                                  ? colorOrGradient
                                  : null,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: isDark
                                          ? Color(0xFF69FF89)
                                          : Colors.black,
                                      width: 3)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                '${widget.firstName[0]}${widget.lastName[0]}'
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: context.responsive
                                      .fontSize(24, min: 18, max: 27),
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

              // Only show swipe instruction and OR divider if no photo uploaded
              if (_uploadedImageUrl == null) ...[
                context.responsive.heightBox(32, min: 28, max: 36),

                // Swipe instruction
                Center(
                  child: Text(
                    '<< Swipe to select a photo >>',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 10, max: 16),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[500],
                    ),
                  ),
                ),

                context.responsive.heightBox(24, min: 20, max: 27),

                // OR divider
                Center(
                  child: Text(
                    'OR',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(16, min: 12, max: 18),
                      fontWeight: FontWeight.w600,
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                  ),
                ),

                context.responsive.heightBox(24, min: 20, max: 27),
              ],

              // Upload photo button
              GestureDetector(
                onTap: _isUploading ? null : _handleUploadPhoto,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: _uploadedImageUrl != null
                        ? (isDark
                            ? Color(0xFF69FF89).withOpacity(0.2)
                            : Colors.green[50])
                        : cardColor,
                    borderRadius: BorderRadius.circular(
                        context.responsive.radius(32, min: 30, max: 34)),
                    border: Border.all(
                        color: _uploadedImageUrl != null
                            ? (isDark ? Color(0xFF69FF89) : Colors.green)
                            : (isDark ? Color(0xFF69FF89) : Colors.grey[300]!)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isUploading)
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          _uploadedImageUrl != null
                              ? Icons.check_circle
                              : Icons.image_outlined,
                          size: 24,
                          color: _uploadedImageUrl != null
                              ? (isDark ? Color(0xFF69FF89) : Colors.green)
                              : textColor,
                        ),
                      SizedBox(width: 12),
                      Text(
                        _uploadedImageUrl != null
                            ? 'Change photo'
                            : 'Upload a photo',
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(16, min: 12, max: 18),
                          fontWeight: FontWeight.w600,
                          color: _uploadedImageUrl != null
                              ? (isDark ? Color(0xFF69FF89) : Colors.green)
                              : textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Spacer(),

              // Continue button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                    foregroundColor: isDark ? Color(0xFF1A1C19) : Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(32, min: 30, max: 34)),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
