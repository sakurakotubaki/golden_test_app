import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  await testMain();
}

Future<void> loadAppFonts() async {
  // FlutterのSDKからRobotoフォントをロード
  final flutterRoot = _findFlutterRoot();
  if (flutterRoot != null) {
    await _loadFont('Roboto', [
      path.join(flutterRoot, 'bin', 'cache', 'artifacts', 'material_fonts', 'Roboto-Regular.ttf'),
    ]);
    await _loadFont('MaterialIcons', [
      path.join(flutterRoot, 'bin', 'cache', 'artifacts', 'material_fonts', 'MaterialIcons-Regular.otf'),
    ]);
  }
}

String? _findFlutterRoot() {
  // FVMまたは通常のFlutterパスを探す
  final possiblePaths = [
    Platform.environment['FLUTTER_ROOT'],
    '/Users/hashimotojunichi/fvm/versions/3.38.1',
    '/usr/local/flutter',
  ];

  for (final p in possiblePaths) {
    if (p != null && Directory(p).existsSync()) {
      return p;
    }
  }
  return null;
}

Future<void> _loadFont(String fontFamily, List<String> fontPaths) async {
  final fontLoader = FontLoader(fontFamily);
  for (final fontPath in fontPaths) {
    final file = File(fontPath);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      fontLoader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
    }
  }
  await fontLoader.load();
}
