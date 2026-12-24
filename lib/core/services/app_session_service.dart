import 'package:divineesoft_gym_pro_app/core/models/user_role.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSession {
  final UserRole? role;
  final String? token;
  final String? memberId;
  final String? branchCode;

  const AppSession({this.role, this.token, this.memberId, this.branchCode});

  bool get isLoggedIn => role != null && token != null && token!.isNotEmpty;
}

class AppSessionService {
  static const String _keyRole = 'gympro_user_role';
  static const String _keyToken = 'gympro_access_token';
  static const String _keyMemberId = 'gympro_member_id';
  static const String _keyBranchCode = 'gympro_branch_code';

  const AppSessionService();

  Future<AppSession> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final roleId = prefs.getString(_keyRole);
    final token = prefs.getString(_keyToken);
    final memberId = prefs.getString(_keyMemberId);
    final branchCode = prefs.getString(_keyBranchCode);

    UserRole? role;
    if (roleId != null) {
      for (final value in UserRole.values) {
        if (value.id == roleId) {
          role = value;
          break;
        }
      }
    }

    return AppSession(
      role: role,
      token: token,
      memberId: memberId,
      branchCode: branchCode,
    );
  }

  Future<void> saveAdminSession({required String token}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRole, UserRole.admin.id);
    await prefs.setString(_keyToken, token);
    await prefs.remove(_keyMemberId);
    await prefs.remove(_keyBranchCode);
  }

  Future<void> saveMemberSession({
    required String token,
    required String memberId,
    required String branchCode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRole, UserRole.member.id);
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyMemberId, memberId);
    await prefs.setString(_keyBranchCode, branchCode);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRole);
    await prefs.remove(_keyToken);
    await prefs.remove(_keyMemberId);
    await prefs.remove(_keyBranchCode);
  }
}
