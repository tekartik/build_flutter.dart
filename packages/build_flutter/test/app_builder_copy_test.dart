@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart';
import 'package:tekartik_android_utils/apk_utils.dart';
import 'package:tekartik_build_flutter/app_builder.dart';
import 'package:tekartik_build_flutter/build_flutter.dart' show platformExeDir;
import 'package:test/test.dart';

void main() {
  group('copy built files', () {
    // A project path relative to the current directory, as tool scripts
    // usually give it (`../my_app`, `apps/my_app`...).
    var top = join('.dart_tool', 'tekartik_build_flutter', 'test', 'copy');
    var appPath = join(top, 'my_app');
    var apkInfo = ApkInfo(
      name: 'com.example.my_app',
      versionName: '1.2.3',
      versionCode: '45',
    );

    setUp(() async {
      await _deleteDir(top);
    });
    tearDown(() async {
      await _deleteDir(top);
    });

    Future<void> writeFile(String path, String content) async {
      var file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(content);
    }

    test('copyApk and copyAab', () async {
      var builder = FlutterAppBuilder(
        context: FlutterAppContext(path: appPath),
      ).defaultFlavorBuilder;
      await writeFile(builder.getApkPath(), 'apk');
      await writeFile(builder.getAabPath(), 'aab');

      await builder.copyApk(apkInfo: apkInfo);
      await builder.copyAab(apkInfo: apkInfo);

      expect(
        File(
          join(appPath, 'deploy', 'apk', 'com.example.my_app_1.2.3_45.apk'),
        ).readAsStringSync(),
        'apk',
      );
      expect(
        File(
          join(appPath, 'deploy', 'aab', 'com.example.my_app_1.2.3_45.aab'),
        ).readAsStringSync(),
        'aab',
      );
    });

    test('copyApk with a flavor', () async {
      var builder = FlutterAppBuilder(
        context: FlutterAppContext(
          path: appPath,
          buildOptions: FlutterAppBuildOptions(flavors: ['dev']),
        ),
      ).flavorBuilder('dev');
      await writeFile(builder.getApkPath(), 'apk dev');

      await builder.copyApk(apkInfo: apkInfo);

      expect(
        File(
          join(appPath, 'deploy', 'apk', 'com.example.my_app_1.2.3_45-dev.apk'),
        ).readAsStringSync(),
        'apk dev',
      );
    });

    test(
      'copyBuiltHostToDeploy keeps the links of a macOS framework',
      () async {
        // A framework of a plugin as flutter builds it: its binary and its
        // Current version are links to Versions/A.
        var builder = FlutterAppBuilder(
          context: FlutterAppContext(path: appPath),
        ).defaultFlavorBuilder;
        var framework = join(
          appPath,
          platformExeDir,
          'my_app.app',
          'Contents',
          'Frameworks',
          'my_plugin.framework',
        );
        await writeFile(join(framework, 'Versions', 'A', 'my_plugin'), 'bin');
        Link(join(framework, 'Versions', 'Current')).createSync('A');
        Link(
          join(framework, 'my_plugin'),
        ).createSync(join('Versions', 'Current', 'my_plugin'));

        var deployPath = await builder.copyBuiltHostToDeploy();

        var deployed = join(
          deployPath,
          'my_app.app',
          'Contents',
          'Frameworks',
          'my_plugin.framework',
        );
        // Copied as links: the same file once loaded (a copy is loaded
        // twice, "Class ... is implemented in both").
        expect(
          Link(join(deployed, 'my_plugin')).targetSync(),
          join('Versions', 'Current', 'my_plugin'),
        );
        expect(Link(join(deployed, 'Versions', 'Current')).targetSync(), 'A');
        expect(File(join(deployed, 'my_plugin')).readAsStringSync(), 'bin');
      },
      skip: Platform.isMacOS ? false : 'macOS host only',
    );
  });
}

Future<void> _deleteDir(String path) async {
  try {
    await Directory(path).delete(recursive: true);
  } catch (_) {}
}
