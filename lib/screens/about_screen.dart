import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../view_models/about_view_model.dart';

/// 앱 정보 화면 `/my/about`. (10주차)
///
/// - 마이페이지의 자식 화면: 가운데 제목 "앱 정보" + 왼쪽 뒤로가기
/// - MovieLog 이름·로고, package_info_plus로 읽은 버전
/// - TMDB 출처 표기: 공식 로고(원본 비율·색 유지, MovieLog 로고보다 작게) + 고지 문구
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  /// TMDB FAQ가 요구하는 고지 문구. 워크북 문구를 그대로 쓴다.
  static const tmdbNotice =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AboutViewModel>();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('앱 정보', style: AppTextStyles.titleMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        children: [
          Center(
            child: Image.asset(
              'assets/logos/movielog_logo.png',
              width: 96,
              height: 96,
              semanticLabel: 'MovieLog 로고',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'MovieLog',
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(color: AppColors.violet),
          ),
          const SizedBox(height: 8),
          Text(
            vm.isLoading ? '버전 확인 중…' : '버전 ${vm.versionText}',
            key: const ValueKey('about-version'),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 32),
          const Divider(height: 1),
          const SizedBox(height: 24),
          Text('데이터 출처', style: AppTextStyles.titleMedium),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
              'assets/logos/tmdb_logo.png',
              // 로고는 비율을 유지한 채 높이만 정한다. MovieLog 로고(96×96)보다 작게(약 154×20).
              height: 20,
              fit: BoxFit.contain,
              semanticLabel: 'TMDB 로고',
            ),
          ),
          const SizedBox(height: 16),
          const Text(tmdbNotice, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 8),
          const Text(
            '영화 정보와 포스터는 TMDB에서 제공받아요.',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
