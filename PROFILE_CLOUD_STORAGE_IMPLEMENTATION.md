# Profile Cloud Storage Implementation

## Overview
This document describes the implementation of cloud storage for user profiles in FuelFit, including username, name (first/last), and profile pictures. All profile data is now persisted in Supabase and synced across devices.

## Features Implemented

### 1. Database Schema
- **Migration File**: [`FuelFit-Backend/supabase/migrations/20260127_add_profile_picture_fields.sql`](FuelFit-Backend/supabase/migrations/20260127_add_profile_picture_fields.sql)
- Added `avatar_color` (INTEGER) and `profile_picture_url` (TEXT) columns to `user_profiles` table
- Created Supabase Storage bucket `profile-pictures` for storing uploaded profile images
- Implemented Row Level Security (RLS) policies for secure access

### 2. Profile Service
- **File**: [`lib/core/services/profile_service.dart`](lib/core/services/profile_service.dart)
- Centralized service for managing profile data
- Key methods:
  - `saveProfile()` - Saves profile data to both local storage (SharedPreferences) and Supabase
  - `loadProfile()` - Loads profile from Supabase and syncs to local storage
  - `uploadProfilePicture()` - Uploads images to Supabase Storage
  - `pickAndUploadProfilePicture()` - Handles image picking and uploading
  - `isUsernameAvailable()` - Checks username availability in real-time
  - `clearProfile()` - Clears profile data on logout

### 3. Profile Setup Flow
- **File**: [`lib/features/profile/presentation/widgets/setup_profile_photo_page.dart`](lib/features/profile/presentation/widgets/setup_profile_photo_page.dart)
- Three-step profile setup:
  1. **Confirm Name**: Enter first and last name
  2. **Create Username**: Choose a unique username with real-time availability checking
  3. **Setup Profile Photo**: Select avatar color or upload custom photo

### 4. Profile Loading
- **File**: [`lib/features/profile/profile_page.dart`](lib/features/profile/profile_page.dart)
- Profile data is automatically loaded from Supabase on app launch
- Data is synced to local storage for offline access
- Profile is cleared on logout

## Data Flow

### On Profile Setup
1. User enters name → validates → proceeds to username
2. User enters username → checks availability via Supabase → proceeds to photo
3. User selects avatar color or uploads photo → saves to Supabase Storage
4. All data saved to both Supabase and local SharedPreferences

### On Login
1. App checks for Supabase session
2. If authenticated, loads profile from Supabase
3. Syncs profile data to local storage
4. Displays profile in UI

### On Logout
1. Clears local profile data (SharedPreferences)
2. Signs out from Supabase
3. Profile data remains in cloud for next login

## Database Structure

### user_profiles Table
```sql
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id),
    first_name TEXT,
    last_name TEXT,
    username TEXT UNIQUE,
    avatar_url TEXT,
    avatar_color INTEGER,
    profile_picture_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE
);
```

### Storage Bucket
- **Bucket Name**: `profile-pictures`
- **Public Access**: Yes (for displaying images)
- **File Structure**: `{user_id}/profile.{ext}`
- **RLS Policies**: Users can only upload/update/delete their own pictures

## Security

### Row Level Security (RLS)
- **SELECT**: Anyone can view profiles (for friend discovery)
- **INSERT**: Users can only create their own profile
- **UPDATE**: Users can only update their own profile
- **DELETE**: Handled via CASCADE on user deletion

### Storage Security
- Users can only upload files to their own folder (`{user_id}/`)
- Public read access for displaying profile pictures
- Automatic cleanup on user deletion

## Dependencies Added
- `image_picker: ^1.0.7` - For selecting profile pictures from gallery

## Testing Checklist
- [ ] Create new profile with name, username, and avatar color
- [ ] Upload custom profile picture
- [ ] Verify username availability checking works
- [ ] Login and verify profile data persists
- [ ] Logout and login again to verify cloud sync
- [ ] Test on multiple devices with same account
- [ ] Verify profile pictures display correctly
- [ ] Test offline mode (should use cached local data)

## Future Enhancements
1. Add profile picture cropping/editing
2. Support for multiple profile picture sizes (thumbnail, full)
3. Profile picture compression before upload
4. Sync status indicator
5. Profile data versioning/history
6. Profile picture caching with CDN

## Migration Instructions

### For Existing Users
1. Run the migration: `supabase db push`
2. Existing users will need to set up their profile (name, username, photo)
3. Local profile data will be migrated to cloud on first setup

### For New Users
1. Profile setup is part of onboarding flow
2. All data automatically saved to cloud
3. Profile persists across devices and logins

## Notes
- Profile data is stored in both local storage (for offline access) and Supabase (for cloud sync)
- Username must be unique across all users
- Avatar color is stored as an integer (Color.value)
- Profile pictures are stored in Supabase Storage with public URLs
- On logout, local data is cleared but cloud data persists
