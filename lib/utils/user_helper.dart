import '../model/user_model.dart';
import 'prefs_helper.dart';

class UserHelper {
  static const String _keyName = 'user_name';
  static const String _keyEmail = 'user_email';
  static const String _keyCollege = 'user_college';
  static const String _keyRole = 'user_role';
  static const String _keyStudentId = 'user_student_id';
  static const String _keyProfilePhoto = 'user_profile_photo';
  static const String _keyLastUpdated = 'user_last_updated';
  static const String _keyUserExists = 'user_exists';

  static Future<bool> saveUser(UserModel user) async {
    try {
      final saved = await Future.wait([
        PrefsHelper.setString(_keyName, user.name),
        PrefsHelper.setString(_keyEmail, user.email),
        PrefsHelper.setString(_keyCollege, user.college),
        PrefsHelper.setString(_keyRole, user.role),
        PrefsHelper.setString(_keyStudentId, user.studentId),
        PrefsHelper.setString(_keyProfilePhoto, user.profilePhotoPath ?? ''),
        PrefsHelper.setString(_keyLastUpdated, user.lastUpdated),
        PrefsHelper.setBool(_keyUserExists, true),
      ]);

      return saved.every((result) => result == true);
    } catch (e) {
      return false;
    }
  }

  static Future<UserModel?> loadUser() async {
    try {
      final userExists = await PrefsHelper.getBool(_keyUserExists, defaultValue: false);
      if (!userExists) return null;

      final name = await PrefsHelper.getString(_keyName) ?? '';
      final email = await PrefsHelper.getString(_keyEmail) ?? '';
      final college = await PrefsHelper.getString(_keyCollege) ?? '';
      final role = await PrefsHelper.getString(_keyRole) ?? '';
      final studentId = await PrefsHelper.getString(_keyStudentId) ?? '';
      final profilePhoto = await PrefsHelper.getString(_keyProfilePhoto);
      final lastUpdated = await PrefsHelper.getString(_keyLastUpdated) ?? '';

      return UserModel(
        name: name,
        email: email,
        college: college,
        role: role,
        studentId: studentId,
        profilePhotoPath: profilePhoto?.isEmpty == true ? null : profilePhoto,
        lastUpdated: lastUpdated,
      );
    } catch (e) {
      return null;
    }
  }

  static Future<bool> userExists() async {
    return await PrefsHelper.getBool(_keyUserExists, defaultValue: false);
  }

  static Future<void> clearUser() async {
    await Future.wait([
      PrefsHelper.remove(_keyName),
      PrefsHelper.remove(_keyEmail),
      PrefsHelper.remove(_keyCollege),
      PrefsHelper.remove(_keyRole),
      PrefsHelper.remove(_keyStudentId),
      PrefsHelper.remove(_keyProfilePhoto),
      PrefsHelper.remove(_keyLastUpdated),
      PrefsHelper.setBool(_keyUserExists, false),
    ]);
  }

  static Future<String> getUserName() async {
    return await PrefsHelper.getString(_keyName) ?? 'User';
  }

  static Future<String> getUserEmail() async {
    return await PrefsHelper.getString(_keyEmail) ?? '';
  }

  static Future<String?> getProfilePhotoPath() async {
    final path = await PrefsHelper.getString(_keyProfilePhoto);
    return path?.isEmpty == true ? null : path;
  }
}

