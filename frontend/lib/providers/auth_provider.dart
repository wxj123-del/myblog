import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  String? _username;
  String? _nickname;
  String? _email;
  String? _avatar;
  String? _role;
  int? _userId;

  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;
  String? get username => _username;
  String? get nickname => _nickname;
  String? get email => _email;
  String? get avatar => _avatar;
  String? get role => _role;
  int? get userId => _userId;

  final ApiService _api = ApiService();

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    _isLoggedIn = token != null;
    _role = prefs.getString('user_role');
    _isAdmin = _role == 'ADMIN';
    _username = prefs.getString('user_username');
    _nickname = prefs.getString('user_nickname');
    _email = prefs.getString('user_email');
    _avatar = prefs.getString('user_avatar');
    _userId = prefs.getInt('user_id');
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final result = await _api.login(username, password);
    if (result['code'] == 200) {
      await _saveUserData(result['data']);
    }
    return result;
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    String? email,
    String? nickname,
  }) async {
    final result = await _api.register(
      username: username,
      password: password,
      email: email,
      nickname: nickname,
    );
    if (result['code'] == 200) {
      await _saveUserData(result['data']);
    }
    return result;
  }

  Future<void> _saveUserData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final user = data['user'] as Map<String, dynamic>?;

    await prefs.setString('auth_token', data['token']);

    if (user != null) {
      _username = user['username'];
      _nickname = user['nickname'] ?? user['username'];
      _email = user['email'];
      _avatar = user['avatar'];
      _role = user['role'] ?? 'USER';
      _isAdmin = _role == 'ADMIN';
      _userId = user['id'] is int ? user['id'] : int.tryParse(user['id'].toString());

      await prefs.setString('user_role', _role!);
      await prefs.setString('user_username', _username ?? '');
      await prefs.setString('user_nickname', _nickname ?? '');
      if (_email != null) await prefs.setString('user_email', _email!);
      if (_avatar != null) await prefs.setString('user_avatar', _avatar!);
      if (_userId != null) await prefs.setInt('user_id', _userId!);
    }

    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await _api.logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_role');
    await prefs.remove('user_username');
    await prefs.remove('user_nickname');
    await prefs.remove('user_email');
    await prefs.remove('user_avatar');
    await prefs.remove('user_id');

    _isLoggedIn = false;
    _isAdmin = false;
    _username = null;
    _nickname = null;
    _email = null;
    _avatar = null;
    _role = null;
    _userId = null;
    notifyListeners();
  }

  Future<bool> checkAuth() async {
    await init();
    return _isLoggedIn;
  }
}
