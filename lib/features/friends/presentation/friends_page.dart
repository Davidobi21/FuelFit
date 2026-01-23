import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/features/friends/data/friends_data_source.dart';
import 'package:opennutritracker/features/friends/domain/entity/friend_entity.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final FriendsDataSource _friendsDataSource = FriendsDataSource();
  List<UserProfileEntity> _suggestedFriends = [];
  List<FriendWithProfile> _myFriends = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final suggested = await _friendsDataSource.getSuggestedFriends();
      final friends = await _friendsDataSource.getFriends();

      setState(() {
        _suggestedFriends = suggested;
        _myFriends = friends;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading friends data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendFriendRequest(String friendUserId) async {
    try {
      await _friendsDataSource.sendFriendRequest(friendUserId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Friend request sent!')),
      );
      _loadData(); // Reload data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending friend request: $e')),
      );
    }
  }

  void _showAddFriendDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildAddFriendSheet(),
    );
  }

  Widget _buildAddFriendSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF1C1C1E),
        borderRadius: BorderRadius.only(
          topLeft:
              Radius.circular(context.responsive.radius(24, min: 22, max: 26)),
          topRight:
              Radius.circular(context.responsive.radius(24, min: 22, max: 26)),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Add Friend',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(24, min: 20, max: 28),
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Search bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by username...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.light
                    ? Color(0xFFF5F5F5)
                    : Color(0xFF2C2C2E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      context.responsive.radius(16, min: 14, max: 18)),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                // TODO: Implement search
              },
            ),
          ),
          SizedBox(height: 20),
          // Suggested friends list
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _suggestedFriends.length,
                    itemBuilder: (context, index) {
                      final user = _suggestedFriends[index];
                      return _buildSuggestedFriendCard(user);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedFriendCard(UserProfileEntity user) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: context.responsive.paddingAll(16, min: 14, max: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Color(0xFFF9F9F9)
            : Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 18)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Color(0xFF69FF89),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.initials,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(20, min: 16, max: 22),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 14, max: 18),
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                if (user.username != null) ...[
                  SizedBox(height: 2),
                  Text(
                    '@${user.username}',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 12, max: 16),
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Add button
          GestureDetector(
            onTap: () {
              _sendFriendRequest(user.id);
              Navigator.pop(context);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Color(0xFF1C1C1C),
                borderRadius: BorderRadius.circular(
                    context.responsive.radius(20, min: 18, max: 22)),
              ),
              child: Row(
                children: [
                  Icon(Icons.add, color: Colors.white, size: 18),
                  SizedBox(width: 4),
                  Text(
                    'Add',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 12, max: 16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Color(0xFFFFF9F0)
          : Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 40),
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 16, 16),
              child: Row(
                children: [
                  Text(
                    'Friends',
                    style: TextStyle(
                      fontSize: r.fontSize(40, min: 32, max: 44),
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  Spacer(),
                  // Notification bell
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 64),
            // Discover Friends section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'Discover Friends',
                    style: TextStyle(
                      fontSize: r.fontSize(24, min: 18, max: 27),
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: _showAddFriendDialog,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Color(0xFF1C1C1C),
                        borderRadius: BorderRadius.circular(
                            r.radius(20, min: 18, max: 22)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 18),
                          SizedBox(width: 4),
                          Text(
                            'Add Friend',
                            style: TextStyle(
                              fontSize: r.fontSize(14, min: 12, max: 16),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            // Friends list
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _suggestedFriends.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '👥',
                                style: TextStyle(fontSize: 64),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No friends yet',
                                style: TextStyle(
                                  fontSize: r.fontSize(18, min: 16, max: 20),
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withOpacity(0.6),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tap "Add Friend" to get started',
                                style: TextStyle(
                                  fontSize: r.fontSize(14, min: 12, max: 16),
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _suggestedFriends.length,
                          itemBuilder: (context, index) {
                            final user = _suggestedFriends[index];
                            return _buildFriendCard(user);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendCard(UserProfileEntity user) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: context.responsive.paddingAll(16, min: 14, max: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(
            context.responsive.radius(20, min: 18, max: 22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF69FF89), Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.initials,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(24, min: 20, max: 28),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 16, max: 20),
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 4),
                if (user.username != null)
                  Text(
                    '@${user.username}',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(14, min: 12, max: 16),
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                  ),
              ],
            ),
          ),
          // Add button
          GestureDetector(
            onTap: () => _sendFriendRequest(user.id),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF1C1C1C),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
