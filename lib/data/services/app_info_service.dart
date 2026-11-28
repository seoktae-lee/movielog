import 'package:package_info_plus/package_info_plus.dart';

/// 앱 버전 문구를 만드는 서비스. (10주차)
///
/// pubspec.yaml의 `version: 1.0.0+1`은 빌드할 때 Android versionName/versionCode,
/// iOS CFBundleShortVersionString/CFBundleVersion으로 들어간다.
/// package_info_plus는 그 값을 **실행 중인 앱**에서 읽으므로, 화면 값과 설치된 빌드가 일치한다.
class AppInfoService {
  AppInfoService({Future<PackageInfo> Function()? loader})
    : _loader = loader ?? PackageInfo.fromPlatform;

  final Future<PackageInfo> Function() _loader;

  static const unknownVersion = '확인할 수 없음';

  /// `1.0.0 (1)` 형태. 버전을 읽지 못하면 [unknownVersion].
  Future<String> loadVersionText() async {
    try {
      final info = await _loader();
      if (info.version.isEmpty) return unknownVersion;
      return info.buildNumber.isEmpty
          ? info.version
          : '${info.version} (${info.buildNumber})';
    } catch (_) {
      // 플러그인을 추가하고 Hot Reload만 하면 MissingPluginException이 난다. (앱을 다시 실행해야 함)
      return unknownVersion;
    }
  }
}
