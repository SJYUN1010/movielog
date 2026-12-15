import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../view_models/about_view_model.dart';
import '../widgets/common_app_bar.dart';

/// 앱 정보 화면입니다. MovieLog 이름·버전과 TMDB 출처 표기를 보여 줍니다.
///
/// 마이페이지의 자식 화면이라 뒤로가기 버튼이 있고, 하단 NavigationBar는 보이지 않습니다.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const routePath = '/my/about';

  /// TMDB FAQ가 안내하는 출처 문구입니다. 워크북에서 정한 문구를 그대로 사용합니다.
  static const tmdbNotice =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/my');
    }
  }

  @override
  Widget build(BuildContext context) {
    final versionLabel = context.watch<AboutViewModel>().versionLabel;

    return Scaffold(
      appBar: CommonAppBar(
        title: '앱 정보',
        centerTitle: true,
        titleStyle: AppTextStyles.subScreenTitle,
        onBack: () => _goBack(context),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Center(
              child: Image.asset('assets/logos/movielog_logo.png', width: 84),
            ),
            const SizedBox(height: 32),
            const Text(
              'MovieLog',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              '버전 $versionLabel',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 36),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gray),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '영화 정보 · TMDB',
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.violet),
                  ),
                  const SizedBox(height: 12),
                  // TMDB 로고는 비율을 바꾸지 않고, MovieLog 로고(84px)보다 작게 보이도록 100px로 둡니다.
                  Image.asset('assets/logos/tmdb_logo.png', width: 100),
                  const SizedBox(height: 16),
                  const Text(tmdbNotice, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 10),
                  const SelectableText(
                    'https://www.themoviedb.org',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('오픈소스 라이선스', style: AppTextStyles.titleMedium),
            const SizedBox(height: 16),
            const Text(
              'Manrope · Material Symbols',
              style: AppTextStyles.bodyMedium,
            ),
            TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'MovieLog',
              ),
              child: const Text('Flutter/패키지 라이선스 보기'),
            ),
          ],
        ),
      ),
    );
  }
}
