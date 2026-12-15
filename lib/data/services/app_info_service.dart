import 'package:package_info_plus/package_info_plus.dart';

/// 설치된 앱의 버전 정보를 읽습니다. `pubspec.yaml`의 `version: 1.0.0+1`에서 만들어진 값입니다.
class AppInfoService {
  /// 버전 이름과 빌드 번호를 `1.0.0 (1)` 형태로 돌려줍니다.
  Future<String> getVersionLabel() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  }
}
