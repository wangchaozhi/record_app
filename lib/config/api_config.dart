/// API 配置
/// 
/// 可以通过环境变量或配置文件来设置 API 地址
/// 
/// 开发环境（模拟器/真机连接本地服务器）：
/// - Android 模拟器访问本地：http://10.0.2.2:8080
/// - iOS 模拟器访问本地：http://localhost:8080
/// - 真机访问本地：http://你的电脑IP:8080
/// 
/// 生产环境：
/// - 设置为实际的服务器地址，如：https://api.example.com
class ApiConfig {
  /// API 基础地址
  /// 
  /// 可以通过编译时环境变量设置：
  /// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.31.226:8080',
  );

  /// 获取完整的 API 基础路径
  static String get apiBase => '$baseUrl/api';

  /// 健康检查端点
  static String get healthCheck => '$baseUrl/health';
}

