import 'package:flutter/foundation.dart';

import '../data/services/app_info_service.dart';

/// 앱 정보 화면의 버전 문구 상태입니다.
class AboutViewModel extends ChangeNotifier {
  AboutViewModel(this._service);

  final AppInfoService _service;

  String _versionLabel = '확인 중...';
  bool _disposed = false;

  String get versionLabel => _versionLabel;

  Future<void> load() async {
    try {
      _versionLabel = await _service.getVersionLabel();
    } catch (_) {
      // 버전을 못 읽어도 앱 정보 화면 전체를 오류로 만들지 않고 문구만 바꿉니다.
      _versionLabel = '확인할 수 없음';
    }
    // 버전을 읽는 동안 화면을 벗어났다면 dispose된 ViewModel을 건드리지 않습니다.
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
