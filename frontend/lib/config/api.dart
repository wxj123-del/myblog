class ApiConfig {
  // 开发环境
  static const String devBaseUrl = 'http://localhost:8080/api';

  // 生产环境 - 改为你的服务器地址
  static const String prodBaseUrl = 'https://api.vonblog.com/api';

  // 当前使用的 Base URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: devBaseUrl,
  );

  // API 路径
  static const String login = '/auth/login';
  static const String authCheck = '/auth/check';
  static const String articles = '/articles';
  static const String comments = '/comments';
  static const String guestbook = '/guestbook';
  static const String diary = '/diary';
  static const String admin = '/admin';
}
