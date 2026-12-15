import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/screens/about_screen.dart';
import 'package:movielog/screens/profile_screen.dart';
import 'package:movielog/theme/app_theme.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:movielog/view_models/auth_view_model.dart';

import 'support/fakes.dart';

class _FakeAppInfoService extends AppInfoService {
  _FakeAppInfoService({this.label = '1.0.0 (1)', this.fail = false, this.gate});

  final String label;
  final bool fail;
  final Completer<void>? gate;

  @override
  Future<String> getVersionLabel() async {
    await gate?.future;
    if (fail) throw Exception('버전을 읽을 수 없음');
    return label;
  }
}

void _useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('AppInfoService', () {
    test('builds "version (build number)" from the installed package info', () async {
      PackageInfo.setMockInitialValues(
        appName: 'MovieLog',
        packageName: 'com.makeus.movielog.app',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );

      expect(await AppInfoService().getVersionLabel(), '1.0.0 (1)');
    });
  });

  group('AboutViewModel', () {
    test('starts with a placeholder and then shows the version label', () async {
      final vm = AboutViewModel(_FakeAppInfoService(label: '1.2.3 (45)'));
      expect(vm.versionLabel, '확인 중...');

      await vm.load();

      expect(vm.versionLabel, '1.2.3 (45)');
    });

    test('a failure only changes the label instead of failing the screen', () async {
      final vm = AboutViewModel(_FakeAppInfoService(fail: true));

      await vm.load();

      expect(vm.versionLabel, '확인할 수 없음');
    });

    test('leaving the screen while reading does not notify a disposed view model', () async {
      final gate = Completer<void>();
      final vm = AboutViewModel(_FakeAppInfoService(gate: gate));
      var notified = 0;
      vm.addListener(() => notified++);

      final loading = vm.load();
      vm.dispose();
      gate.complete();
      await loading; // dispose 뒤 notifyListeners를 부르면 여기서 오류가 납니다.

      expect(notified, 0);
    });
  });

  group('AboutScreen', () {
    Future<void> pumpAbout(WidgetTester tester, AppInfoService service, {bool pushed = true}) async {
      _useMobileViewport(tester);
      final router = GoRouter(
        initialLocation: pushed ? '/my' : AboutScreen.routePath,
        routes: [
          GoRoute(
            path: '/my',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.push(AboutScreen.routePath),
                  child: const Text('앱 정보 열기'),
                ),
              ),
            ),
            routes: [
              GoRoute(
                path: 'about',
                builder: (context, state) => ChangeNotifierProvider(
                  create: (_) => AboutViewModel(service)..load(),
                  child: const AboutScreen(),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: router));
      if (pushed) {
        await tester.tap(find.text('앱 정보 열기'));
        await tester.pumpAndSettle();
      } else {
        await tester.pumpAndSettle();
      }
    }

    testWidgets('shows the app name, the installed version and the TMDB attribution', (tester) async {
      await pumpAbout(tester, _FakeAppInfoService());

      expect(find.text('앱 정보'), findsOneWidget);
      expect(find.text('MovieLog'), findsOneWidget);
      expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
      expect(find.text('영화 정보 · TMDB'), findsOneWidget);
      expect(
        find.text('This product uses the TMDB API but is not endorsed or certified by TMDB.'),
        findsOneWidget,
      );
      expect(find.text('Manrope · Material Symbols'), findsOneWidget);
    });

    testWidgets('shows a placeholder while reading, then the version', (tester) async {
      final gate = Completer<void>();
      await pumpAbout(tester, _FakeAppInfoService(gate: gate), pushed: false);

      expect(find.text('버전 확인 중...'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
    });

    testWidgets('an unreadable version shows 확인할 수 없음 and the rest of the screen stays', (tester) async {
      await pumpAbout(tester, _FakeAppInfoService(fail: true));

      expect(find.text('버전 확인할 수 없음'), findsOneWidget);
      expect(find.text('영화 정보 · TMDB'), findsOneWidget);
    });

    testWidgets('the TMDB logo is not bigger than the MovieLog logo', (tester) async {
      await pumpAbout(tester, _FakeAppInfoService());

      final movielog = tester.getSize(find.byWidgetPredicate(
        (w) => w is Image && (w.image as AssetImage).assetName == 'assets/logos/movielog_logo.png',
      ));
      final tmdb = tester.getSize(find.byWidgetPredicate(
        (w) => w is Image && (w.image as AssetImage).assetName == 'assets/logos/tmdb_logo.png',
      ));

      expect(tmdb.width, lessThanOrEqualTo(movielog.width * 1.25));
      expect(tmdb.height, lessThan(movielog.height)); // 면적도 MovieLog 로고보다 작게
    });

    testWidgets('has a back arrow that returns to the previous screen and no bottom bar', (tester) async {
      await pumpAbout(tester, _FakeAppInfoService());

      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.byTooltip('뒤로가기'));
      await tester.pumpAndSettle();

      expect(find.text('앱 정보 열기'), findsOneWidget);
    });
  });

  testWidgets('the my page ⓘ button opens the about route', (tester) async {
    _useMobileViewport(tester);
    final auth = (await tester.runAsync(signedInAuthViewModel))!;
    await tester.runAsync(auth.loadMember);
    final router = GoRouter(
      initialLocation: '/my',
      routes: [
        GoRoute(
          path: '/my',
          builder: (context, state) => const ProfileScreen(),
          routes: [
            GoRoute(
              path: 'about',
              builder: (context, state) => const Scaffold(body: Text('앱 정보 화면')),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: auth,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );

    expect(find.byTooltip('앱 정보'), findsOneWidget);
    expect(find.text('로그아웃'), findsOneWidget); // 로그아웃 버튼은 그대로 있음

    await tester.tap(find.byTooltip('앱 정보'));
    await tester.pumpAndSettle();

    expect(find.text('앱 정보 화면'), findsOneWidget);
  });
}
