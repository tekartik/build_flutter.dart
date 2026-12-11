import 'dart:io';

import 'package:path/path.dart';
import 'package:tekartik_app_args/arg_parser.dart';
import 'package:tekartik_build_menu_flutter/app_build_menu.dart';

Future<void> main(List<String> arguments) async {
  fbm(arguments);
}

/// Splits the positional [arguments] of `fbm` into the app path and the menu
/// commands run at start.
///
/// The first one is the app path, unless it is a number that is not a folder
/// of [currentPath] (the current directory by default): `fbm 2 1` runs the
/// items 2 then 1 of the app of the current directory, as `fbm . 2 1` does.
({String path, List<String> commands}) fbmSplitArguments(
  List<String> arguments, {
  String? currentPath,
}) {
  currentPath ??= Directory.current.path;
  if (arguments.isEmpty) {
    return (path: currentPath, commands: <String>[]);
  }
  var first = arguments.first;
  if (int.tryParse(first) != null &&
      !Directory(join(currentPath, first)).existsSync()) {
    return (path: currentPath, commands: arguments);
  }
  return (path: first, commands: arguments.sublist(1));
}

void fbm(List<String> arguments) {
  var flagHelp = Flag.arg('help', abbr: 'h', help: 'Display help');
  var optionFlavors = MultiOption.arg('flavors', help: 'Flavors');
  var parser = ArgumentParser()..addArguments([flagHelp, optionFlavors]);
  var result = parser.parse(arguments);
  if (flagHelp.on) {
    stdout.writeln('fbm [options] [path] [menu commands]');
    stdout.writeln(
      'The path defaults to the current directory, '
      'fbm 2 1 runs the items 2 then 1 of its menu (same as fbm . 2 1)',
    );
    stdout.writeln(parser.raw.usage);
    exit(0);
  }
  var split = fbmSplitArguments(result.raw.rest);
  if (!Directory(split.path).existsSync()) {
    stderr.writeln('fbm: no such app folder: ${absolute(split.path)}');
    exit(1);
  }
  mainMenuConsole(split.commands, () {
    menuAppContent(path: split.path, flavors: optionFlavors.list);
  });
}
