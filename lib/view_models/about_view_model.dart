import 'package:flutter/foundation.dart';

import '../data/services/app_info_service.dart';

/// 앱 정보 화면 상태. 읽어 온 버전 문구를 화면에 전달한다. (10주차)
class AboutViewModel extends ChangeNotifier {
  AboutViewModel(this._service);

  final AppInfoService _service;

  String? _versionText;
  bool _disposed = false;

  /// null이면 아직 읽는 중.
  String? get versionText => _versionText;
  bool get isLoading => _versionText == null;

  Future<void> load() async {
    final text = await _service.loadVersionText();
    if (_disposed) return; // 읽는 사이 화면을 벗어났으면 알리지 않는다.
    _versionText = text;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
