@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart';
import 'package:tekartik_build_menu_flutter/src/bin/fbm.dart';
import 'package:test/test.dart';

void main() {
  group('fbmSplitArguments', () {
    late Directory dir;
    setUpAll(() async {
      dir = await Directory.systemTemp.createTemp('fbm_test');
      await Directory(join(dir.path, 'app')).create();
      await Directory(join(dir.path, '3')).create();
    });
    tearDownAll(() async {
      await dir.delete(recursive: true);
    });

    /// The path then the commands, records compare their lists by identity.
    List<Object> split(List<String> arguments) {
      var result = fbmSplitArguments(arguments, currentPath: dir.path);
      return [result.path, result.commands];
    }

    test('no arguments', () {
      expect(split([]), [dir.path, <String>[]]);
    });
    test('commands only', () {
      expect(split(['2', '1']), [
        dir.path,
        ['2', '1'],
      ]);
      expect(split(['2']), [
        dir.path,
        ['2'],
      ]);
    });
    test('path then commands', () {
      expect(split(['.', '2', '1']), [
        '.',
        ['2', '1'],
      ]);
      expect(split(['app', '2']), [
        'app',
        ['2'],
      ]);
      expect(split(['../other']), ['../other', <String>[]]);
    });
    test('a numbered folder is a path', () {
      expect(split(['3', '1']), [
        '3',
        ['1'],
      ]);
    });
  });
}
