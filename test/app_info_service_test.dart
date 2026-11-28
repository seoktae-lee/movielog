import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:package_info_plus/package_info_plus.dart';

PackageInfo _info(String version, String build) => PackageInfo(
  appName: 'MovieLog',
  packageName: 'com.makeus.movielog.app',
  version: version,
  buildNumber: build,
);

void main() {
  group('AppInfoService', () {
    test('pubspec version 1.0.0+1 → "1.0.0 (1)"', () async {
      final service = AppInfoService(loader: () async => _info('1.0.0', '1'));
      expect(await service.loadVersionText(), '1.0.0 (1)');
    });

    test('빌드 번호가 없으면 버전 이름만', () async {
      final service = AppInfoService(loader: () async => _info('1.0.0', ''));
      expect(await service.loadVersionText(), '1.0.0');
    });

    test('플러그인 오류(MissingPluginException 등)면 "확인할 수 없음"', () async {
      final service = AppInfoService(loader: () async => throw Exception('x'));
      expect(await service.loadVersionText(), AppInfoService.unknownVersion);
    });

    test('버전이 비어 있으면 "확인할 수 없음"', () async {
      final service = AppInfoService(loader: () async => _info('', ''));
      expect(await service.loadVersionText(), AppInfoService.unknownVersion);
    });
  });

  group('AboutViewModel', () {
    test('load 전에는 로딩, 후에는 버전 문구', () async {
      final vm = AboutViewModel(
        AppInfoService(loader: () async => _info('1.0.0', '1')),
      );
      expect(vm.isLoading, isTrue);
      await vm.load();
      expect(vm.isLoading, isFalse);
      expect(vm.versionText, '1.0.0 (1)');
    });

    test('읽는 중에 dispose되면 알리지 않는다', () async {
      final vm = AboutViewModel(
        AppInfoService(loader: () async => _info('1.0.0', '1')),
      );
      final future = vm.load();
      vm.dispose();
      await future; // 예외 없이 끝나야 한다.
    });
  });
}
