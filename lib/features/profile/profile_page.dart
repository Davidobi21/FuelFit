import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/entity/user_bmi_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/services/profile_service.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/bmi_overview.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_gender_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_goal_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_height_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_pal_category_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_weight_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/setup_profile_photo_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/edit_profile_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/personal_details_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/preferences_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/edit_nutrition_goals_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/tracking_reminders_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/weight_history_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/language_selector_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/export_pdf_page.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/logout_confirmation_dialog.dart';
import 'package:opennutritracker/features/settings/settings_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onProfileUpdated;

  const ProfilePage({super.key, this.onProfileUpdated});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ProfileBloc _profileBloc;
  final ProfileService _profileService = ProfileService();
  String? _firstName;
  String? _lastName;
  String? _username;
  Color? _avatarColor;
  String? _profilePictureUrl;

  @override
  void initState() {
    _profileBloc = locator<ProfileBloc>();
    _loadProfileData();
    super.initState();
  }

  Future<void> _loadProfileData() async {
    // Load profile from Supabase (which also syncs to local storage)
    final profileData = await _profileService.loadProfile();

    if (profileData != null) {
      setState(() {
        _firstName = profileData['firstName'];
        _lastName = profileData['lastName'];
        _username = profileData['username'];
        final colorValue = profileData['avatarColor'];
        if (colorValue != null) {
          _avatarColor = Color(colorValue);
        }
        _profilePictureUrl = profileData['profilePictureUrl'];
      });
    }
  }

  Future<void> _startProfileSetup() async {
    // Check if profile already exists
    final hasProfile =
        _firstName != null && _lastName != null && _username != null;

    if (hasProfile) {
      // Show edit profile page
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditProfilePage(
            firstName: _firstName!,
            lastName: _lastName!,
            username: _username!,
            avatarColor: _avatarColor?.value,
            profilePictureUrl: _profilePictureUrl,
          ),
        ),
      );
    } else {
      // Show full profile setup flow
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ConfirmNamePage(),
        ),
      );
    }

    // Reload profile data after returning
    await _loadProfileData();
    // Notify parent that profile was updated
    widget.onProfileUpdated?.call();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return BlocBuilder<ProfileBloc, ProfileState>(
      bloc: _profileBloc,
      builder: (context, state) {
        if (state is ProfileInitial) {
          _profileBloc.add(LoadProfileEvent());
          return _getLoadingContent();
        } else if (state is ProfileLoadingState) {
          return _getLoadingContent();
        } else if (state is ProfileLoadedState) {
          return _getLoadedContent(context, state.userBMI, state.userEntity,
              state.usesImperialUnits);
        } else {
          return _getLoadingContent();
        }
      },
    );
  }

  Widget _getLoadingContent() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _getLoadedContent(BuildContext context, UserBMIEntity userBMIEntity,
      UserEntity user, bool usesImperialUnits) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 48, 16, 120),
      children: [
        // Profile Title
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 24, top: 32),
          child: Text(
            'Profile',
            style: TextStyle(
              fontSize: context.responsive.fontSize(36, min: 27, max: 41),
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ),

        // Name Card
        _buildNameCard(),

        context.responsive.heightBox(24, min: 20, max: 27),

        // Account Section
        _buildSectionHeader('Account'),
        _buildCard([
          _buildListTile(
            icon: Icons.badge_outlined,
            title: 'Personal Details',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PersonalDetailsPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.settings_outlined,
            title: 'Preferences',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PreferencesPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.translate,
            title: 'Language',
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const LanguageSelectorPage(),
              );
            },
          ),
        ]),

        context.responsive.heightBox(24, min: 20, max: 27),

        // Goals & Tracking Section
        _buildSectionHeader('Goals & Tracking'),
        _buildCard([
          _buildListTile(
            icon: Icons.adjust,
            title: 'Edit Nutrition Goals',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const EditNutritionGoalsPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.notifications_outlined,
            title: 'Tracking Reminders',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const TrackingRemindersPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.history,
            title: 'Weight History',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const WeightHistoryPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.circle_outlined,
            title: 'Ring Colors Explained',
            onTap: () {},
          ),
        ]),

        context.responsive.heightBox(24, min: 20, max: 27),

        // Widgets Section
        _buildSectionHeaderWithAction(
          'Widgets',
          'How to add?',
          () {},
        ),
        // Widget preview could go here

        context.responsive.heightBox(24, min: 20, max: 27),

        // Support & Legal Section
        _buildSectionHeader('Support & Legal'),
        _buildCard([
          _buildListTile(
            icon: Icons.campaign_outlined,
            title: 'Request a Feature',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.email_outlined,
            title: 'Support Email',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.ios_share,
            title: 'Export PDF Summary Report',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ExportPDFPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.sync,
            title: 'Sync Data',
            subtitle: 'Last Synced: 1:43 PM',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.description_outlined,
            title: 'Terms and Conditions',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.shield_outlined,
            title: 'Privacy Policy',
            onTap: () {},
          ),
        ]),

        context.responsive.heightBox(24, min: 20, max: 27),

        // Follow Us Section
        _buildSectionHeader('Follow Us'),
        _buildCard([
          _buildListTile(
            icon: Icons.camera_alt,
            title: 'Instagram',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.music_note,
            title: 'TikTok',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.close,
            title: 'X',
            onTap: () {},
          ),
        ]),

        context.responsive.heightBox(24, min: 20, max: 27),

        // Account Actions Section
        _buildSectionHeader('Account Actions'),
        _buildCard([
          _buildListTile(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () async {
              final result = await showDialog<bool>(
                context: context,
                builder: (context) => const LogoutConfirmationDialog(),
              );
              if (result == true && mounted) {
                try {
                  // Clear profile data from local storage
                  await _profileService.clearProfile();

                  // Sign out from Supabase
                  await Supabase.instance.client.auth.signOut();

                  // Show success message
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Logged out successfully')),
                    );
                  }
                } catch (error) {
                  // Show error message
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error logging out: $error')),
                    );
                  }
                }
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1),
          ),
          _buildListTile(
            icon: Icons.person_remove_outlined,
            title: 'Delete Account',
            onTap: () async {
              final result = await showDialog<bool>(
                context: context,
                builder: (context) => const DeleteAccountConfirmationDialog(),
              );
              if (result == true) {
                // TODO: Implement account deletion logic
              }
            },
          ),
        ]),

        context.responsive.heightBox(32, min: 28, max: 36),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: context.responsive.fontSize(16, min: 12, max: 18),
          fontWeight: FontWeight.w600,
          color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildSectionHeaderWithAction(
      String title, String actionText, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              fontWeight: FontWeight.w600,
              color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              actionText,
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                fontWeight: FontWeight.w600,
                color: isDark ? Color(0xFF69FF89) : Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D2A) : Colors.white,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildNameCard() {
    final hasName = _firstName != null && _lastName != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D2A) : Colors.white,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: context.responsive.paddingSymmetric(
            horizontal: 16,
            vertical: 12,
            minH: 12,
            maxH: 18,
            minV: 9,
            maxV: 13),
        leading: _profilePictureUrl != null
            ? Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(_profilePictureUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : (hasName && _avatarColor != null
                ? Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _avatarColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${_firstName![0]}${_lastName![0]}'.toUpperCase(),
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(20, min: 15, max: 23),
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                : Icon(
                    Icons.person_outline,
                    size: 24,
                    color: textColor,
                  )),
        title: Text(
          hasName ? '$_firstName $_lastName' : 'Tap to set name',
          style: TextStyle(
            fontSize: context.responsive.fontSize(18, min: 13, max: 20),
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        subtitle: _username != null
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '@$_username',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: subtitleColor,
                  ),
                ),
              )
            : Text(
                'and username',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                  color: subtitleColor,
                ),
              ),
        trailing: Icon(
          Icons.chevron_right,
          color: isDark ? Color(0xFF8B9389) : Colors.grey[400],
        ),
        onTap: _startProfileSetup,
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return ListTile(
      contentPadding: context.responsive.paddingSymmetric(
          horizontal: 16, vertical: 8, minH: 12, maxH: 18, minV: 6, maxV: 9),
      leading: Icon(
        icon,
        size: 24,
        color: textColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: context.responsive.fontSize(16, min: 12, max: 18),
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
      subtitle: subtitle != null
          ? Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                  color: subtitleColor,
                ),
              ),
            )
          : null,
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? Color(0xFF8B9389) : Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  Future<void> _showPersonalDetailsDialog(
      BuildContext context, UserEntity user, bool usesImperialUnits) async {
    // Show a dialog with all personal details that can be edited
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Personal Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('Weight'),
                subtitle: Text(
                    '${_profileBloc.getDisplayWeight(user, usesImperialUnits)} ${usesImperialUnits ? 'lbs' : 'kg'}'),
                onTap: () {
                  Navigator.pop(context);
                  _showSetWeightDialog(context, user, usesImperialUnits);
                },
              ),
              ListTile(
                title: Text('Height'),
                subtitle: Text(
                    '${_profileBloc.getDisplayHeight(user, usesImperialUnits)} ${usesImperialUnits ? 'ft' : 'cm'}'),
                onTap: () {
                  Navigator.pop(context);
                  _showSetHeightDialog(context, user, usesImperialUnits);
                },
              ),
              ListTile(
                title: Text('Age'),
                subtitle: Text('${user.age} years'),
                onTap: () {
                  Navigator.pop(context);
                  _showSetBirthdayDialog(context, user);
                },
              ),
              ListTile(
                title: Text('Gender'),
                subtitle: Text(user.gender.getName(context)),
                onTap: () {
                  Navigator.pop(context);
                  _showSetGenderDialog(context, user);
                },
              ),
              ListTile(
                title: Text('Activity Level'),
                subtitle: Text(user.pal.getName(context)),
                onTap: () {
                  Navigator.pop(context);
                  _showSetPALCategoryDialog(context, user);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSetPALCategoryDialog(
      BuildContext context, UserEntity userEntity) async {
    final selectedPalCategory = await showDialog<UserPALEntity>(
        context: context,
        builder: (BuildContext context) => const SetPALCategoryDialog());
    if (selectedPalCategory != null) {
      userEntity.pal = selectedPalCategory;
      _profileBloc.updateUser(userEntity);
    }
  }

  Future<void> _showSetGoalDialog(
      BuildContext context, UserEntity userEntity) async {
    final selectedGoal = await showDialog<UserWeightGoalEntity>(
        context: context,
        builder: (BuildContext context) => const SetWeightGoalDialog());
    if (selectedGoal != null) {
      userEntity.goal = selectedGoal;
      _profileBloc.updateUser(userEntity);
    }
  }

  Future<void> _showSetHeightDialog(BuildContext context, UserEntity userEntity,
      bool usesImperialUnits) async {
    final selectedHeight = await showDialog<double>(
        context: context,
        builder: (context) => SetHeightDialog(
              userHeight: usesImperialUnits
                  ? UnitCalc.cmToFeet(userEntity.heightCM)
                  : userEntity.heightCM,
              usesImperialUnits: usesImperialUnits,
            ));
    if (selectedHeight != null) {
      if (usesImperialUnits) {
        userEntity.heightCM = UnitCalc.feetToCm(selectedHeight);
      } else {
        userEntity.heightCM = selectedHeight;
      }

      _profileBloc.updateUser(userEntity);
    }
  }

  Future<void> _showSetWeightDialog(BuildContext context, UserEntity userEntity,
      bool usesImperialSystem) async {
    final selectedWeight = await showDialog<double>(
        context: context,
        builder: (context) => SetWeightDialog(
              userWeight: usesImperialSystem
                  ? UnitCalc.kgToLbs(userEntity.weightKG)
                  : userEntity.weightKG,
              usesImperialUnits: usesImperialSystem,
            ));
    if (selectedWeight != null) {
      if (usesImperialSystem) {
        userEntity.weightKG = UnitCalc.lbsToKg(selectedWeight);
      } else {
        userEntity.weightKG = selectedWeight;
      }
      _profileBloc.updateUser(userEntity);
    }
  }

  Future<void> _showSetBirthdayDialog(
      BuildContext context, UserEntity userEntity) async {
    final selectedDate = await showDatePicker(
        context: context,
        initialDate: userEntity.birthday,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100));
    if (selectedDate != null) {
      userEntity.birthday = selectedDate;
      _profileBloc.updateUser(userEntity);
    }
  }

  Future<void> _showSetGenderDialog(
      BuildContext context, UserEntity userEntity) async {
    final selectedGender = await showDialog<UserGenderEntity>(
        context: context,
        builder: (BuildContext context) => const SetGenderDialog());
    if (selectedGender != null) {
      userEntity.gender = selectedGender;

      _profileBloc.updateUser(userEntity);
    }
  }
}
