import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingjuan/core/updates/app_release.dart';
import 'package:qingjuan/core/updates/app_update_controller.dart';
import 'package:qingjuan/core/updates/app_update_service.dart';
import 'package:qingjuan/features/settings/widgets/app_update_card.dart';

void main() {
  testWidgets(
      'settings check shows a release and download action at narrow width',
      (tester) async {
    final controller = AppUpdateController(
        service: _Service(),
        windows: true,
        versionLoader: () async => '2.1.1+41',
        exitForInstall: () async {});
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(FluentApp(
        home: ScaffoldPage(
            content: SingleChildScrollView(
                child: AppUpdateCard(controller: controller)))));
    await tester.tap(find.text('检查更新'));
    await tester.pumpAndSettle();
    expect(find.text('发现新版本 2.2.0'), findsOneWidget);
    expect(find.text('下载更新'), findsOneWidget);
    expect(find.textContaining('2.1.1+41'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('startup update dialog opens settings or can be dismissed',
      (tester) async {
    final controller = AppUpdateController(
        service: _Service(),
        windows: true,
        versionLoader: () async => '2.1.1',
        exitForInstall: () async {});
    addTearDown(controller.dispose);
    var opened = false;
    Widget banner() => FluentApp(
        home: ScaffoldPage(
            content: AppUpdateBanner(
                controller: controller, onOpenSettings: () => opened = true)));

    await tester.pumpWidget(banner());
    await controller.checkOnStartup();
    await tester.pumpAndSettle();
    expect(find.byType(ContentDialog), findsOneWidget);
    expect(find.text('更新说明'), findsOneWidget);

    await tester.tap(find.text('稍后提醒'));
    await tester.pumpAndSettle();
    expect(find.byType(ContentDialog), findsNothing);
    expect(opened, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    final secondController = AppUpdateController(
        service: _Service(),
        windows: true,
        versionLoader: () async => '2.1.1',
        exitForInstall: () async {});
    addTearDown(secondController.dispose);
    await tester.pumpWidget(FluentApp(
        home: ScaffoldPage(
            content: AppUpdateBanner(
                controller: secondController,
                onOpenSettings: () => opened = true))));
    await secondController.checkOnStartup();
    await tester.pumpAndSettle();
    expect(find.byType(ContentDialog), findsOneWidget);
    await tester.tap(find.text('查看更新'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(find.byType(ContentDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _Service extends AppUpdateService {
  @override
  Future<AppRelease?> check({required bool windows}) async => AppRelease(
        version: const AppVersion(2, 2, 0),
        notes: '改进软件更新与安装体验。',
        pageUrl: Uri.parse(
            'https://github.com/qingscroll/QingJuan/releases/tag/v2.2.0'),
        asset: ReleaseAsset(
            name: 'setup.exe',
            url: Uri.parse(
                'https://github.com/qingscroll/QingJuan/releases/download/v2.2.0/setup.exe'),
            size: 3),
        checksum: ReleaseAsset(
            name: 'setup.exe.sha256',
            url: Uri.parse(
                'https://github.com/qingscroll/QingJuan/releases/download/v2.2.0/setup.exe.sha256'),
            size: 120),
      );
}
