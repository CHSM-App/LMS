/// Build-time configuration: flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
abstract final class Env {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://learning.vengurlatech.com/api/v1');
  /// Website that serves the live room page. Defaults to the API's own origin (the API serves the web build).
  static const webBaseUrl = String.fromEnvironment('WEB_BASE_URL', defaultValue: '');
  static String get webOrigin => webBaseUrl.isNotEmpty ? webBaseUrl : apiBaseUrl.replaceFirst(RegExp(r'/api/v\d+/?$'), '');
  static const isRelease = bool.fromEnvironment('dart.vm.product');
}
