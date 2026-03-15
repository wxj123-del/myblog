import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          SharedPreferences.getInstance().then((prefs) {
            prefs.remove('auth_token');
          });
        }
        return handler.next(error);
      },
    ));
  }

  // ==================== Auth ====================

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _dio.post(ApiConfig.login, data: {
      'username': username,
      'password': password,
    });
    final data = response.data as Map<String, dynamic>;
    if (data['code'] == 200 && data['data'] != null) {
      final loginData = data['data'];
      final token = loginData['token'];
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
      }
    }
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    String? email,
    String? nickname,
  }) async {
    final body = <String, dynamic>{
      'username': username,
      'password': password,
    };
    if (email != null) body['email'] = email;
    if (nickname != null) body['nickname'] = nickname;

    final response = await _dio.post('/auth/register', data: body);
    final data = response.data;
    if (data['code'] == 200 && data['data'] != null && data['data']['token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['data']['token']);
    }
    return data;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') != null;
  }

  // ==================== User ====================

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get('/user/profile');
    return response.data;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put('/user/profile', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    final response = await _dio.put('/user/password', data: {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
    return response.data;
  }

  // ==================== Activities ====================

  Future<Map<String, dynamic>> getActivities({int page = 0, int size = 20}) async {
    final response = await _dio.get('/activities', queryParameters: {'page': page, 'size': size});
    return response.data;
  }

  Future<Map<String, dynamic>> createActivity(Map<String, dynamic> data) async {
    final response = await _dio.post('/activities', data: data);
    return response.data;
  }

  Future<void> deleteActivity(int id) async {
    await _dio.delete('/activities/$id');
  }

  // ==================== Upload ====================

  Future<Map<String, dynamic>> uploadImage(List<int> bytes, String filename) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: DioMediaType.parse(_guessMimeType(filename)),
      ),
    });
    final response = await _dio.post('/upload', data: formData);
    return response.data;
  }

  Future<List<dynamic>> uploadMultipleImages(List<Map<String, dynamic>> files) async {
    final formData = FormData();
    for (final f in files) {
      formData.files.add(MapEntry('files', MultipartFile.fromBytes(
        f['bytes'] as List<int>,
        filename: f['name'] as String,
        contentType: DioMediaType.parse(_guessMimeType(f['name'] as String)),
      )));
    }
    final response = await _dio.post('/upload/multiple', data: formData);
    return response.data['data'] ?? [];
  }

  String _guessMimeType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'png': return 'image/png';
      case 'gif': return 'image/gif';
      case 'webp': return 'image/webp';
      case 'bmp': return 'image/bmp';
      default: return 'image/jpeg';
    }
  }

  // ==================== Chat ====================

  Future<Map<String, dynamic>> sendChat(String message, List<Map<String, String>> history) async {
    final response = await _dio.post('/chat', data: {
      'message': message,
      'history': history,
    });
    return response.data;
  }

  // ==================== Stats ====================

  Future<Map<String, dynamic>> getStats() async {
    final response = await _dio.get('/stats');
    return response.data;
  }

  // ==================== Articles ====================

  Future<Map<String, dynamic>> getArticles({int page = 0, int size = 10}) async {
    final response = await _dio.get(ApiConfig.articles, queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getArticlesByCategory(String category, {int page = 0, int size = 10}) async {
    final response = await _dio.get('${ApiConfig.articles}/category/$category', queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getArticlesByTag(String tag, {int page = 0, int size = 10}) async {
    final response = await _dio.get('${ApiConfig.articles}/tag/$tag', queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data;
  }

  Future<List<String>> getAllTags() async {
    final response = await _dio.get('${ApiConfig.articles}/tags');
    final data = response.data['data'];
    if (data is List) return data.cast<String>();
    return [];
  }

  Future<Map<String, dynamic>> getArticleDetail(int id) async {
    final response = await _dio.get('${ApiConfig.articles}/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> searchArticles(String keyword, {int page = 0, int size = 10}) async {
    final response = await _dio.get('${ApiConfig.articles}/search', queryParameters: {
      'keyword': keyword,
      'page': page,
      'size': size,
    });
    return response.data;
  }

  Future<void> likeArticle(int id) async {
    await _dio.post('${ApiConfig.articles}/$id/like');
  }

  // ==================== Comments ====================

  Future<Map<String, dynamic>> getArticleComments(int articleId, {int page = 0, int size = 20}) async {
    final response = await _dio.get('${ApiConfig.comments}/article/$articleId', queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> addComment(int articleId, Map<String, dynamic> comment) async {
    final response = await _dio.post('${ApiConfig.comments}/article/$articleId', data: comment);
    return response.data;
  }

  Future<Map<String, dynamic>> replyComment(int parentId, Map<String, dynamic> comment) async {
    final response = await _dio.post('${ApiConfig.comments}/$parentId/reply', data: comment);
    return response.data;
  }

  // ==================== Guestbook ====================

  Future<Map<String, dynamic>> getGuestbook({int page = 0, int size = 20}) async {
    final response = await _dio.get(ApiConfig.guestbook, queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> addGuestbookMessage(Map<String, dynamic> comment) async {
    final response = await _dio.post(ApiConfig.guestbook, data: comment);
    return response.data;
  }

  // ==================== Diary (Admin Only) ====================

  Future<Map<String, dynamic>> getDiary({int page = 0, int size = 10}) async {
    final response = await _dio.get(ApiConfig.diary, queryParameters: {
      'page': page,
      'size': size,
    });
    return response.data;
  }

  // ==================== Admin ====================

  Future<Map<String, dynamic>> adminGetArticles({String? category, int page = 0, int size = 10}) async {
    final params = <String, dynamic>{'page': page, 'size': size};
    if (category != null) params['category'] = category;
    final response = await _dio.get('${ApiConfig.admin}/articles', queryParameters: params);
    return response.data;
  }

  Future<Map<String, dynamic>> adminCreateArticle(Map<String, dynamic> article) async {
    final response = await _dio.post('${ApiConfig.admin}/articles', data: article);
    return response.data;
  }

  Future<Map<String, dynamic>> adminUpdateArticle(int id, Map<String, dynamic> article) async {
    final response = await _dio.put('${ApiConfig.admin}/articles/$id', data: article);
    return response.data;
  }

  Future<void> adminDeleteArticle(int id) async {
    await _dio.delete('${ApiConfig.admin}/articles/$id');
  }

  Future<void> adminTogglePublish(int id) async {
    await _dio.put('${ApiConfig.admin}/articles/$id/toggle-publish');
  }

  Future<void> adminTogglePin(int id) async {
    await _dio.put('${ApiConfig.admin}/articles/$id/toggle-pin');
  }

  Future<void> adminDeleteComment(int id) async {
    await _dio.delete('${ApiConfig.admin}/comments/$id');
  }
}
