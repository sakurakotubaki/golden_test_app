# Golden Test App

Flutter の `golden_test` パッケージを使用した Visual Regression Testing (VRT) のサンプルプロジェクトです。

## 概要

このプロジェクトでは、画面遷移を含むFlutterアプリのビジュアルリグレッションテストを実装しています。ライトモードとダークモードの両方でスクリーンショットを比較し、UIの変更を検出します。

## アプリ構成

- **MyHomePage**: ホーム画面（「Next Page」ボタンで次画面へ遷移）
- **NextPage**: 遷移先画面（「Welcome to the Next Page」テキストと戻るボタン）

## テストケース

| テストケース | 説明 | テーマ |
|-------------|------|--------|
| HomePage - 初期表示 | ホーム画面のスクリーンショット比較 | Light / Dark |
| NextPage - 遷移後の表示 | 遷移先画面のスクリーンショット比較 | Light / Dark |
| ボタンタップで画面遷移 | ボタンタップ → 画面遷移 → 表示確認 | - |

## 実行コマンド

```bash
# 依存関係のインストール
flutter pub get

# ゴールデンテストの実行（比較モード）
flutter test test/navigation_golden_test.dart

# ゴールデン画像の更新（基準画像を再生成）
flutter test test/navigation_golden_test.dart --update-goldens
```

## フォント表示の設定

Flutterのゴールデンテストでは、デフォルトでテスト用の「Ahem」フォントが使用されるため、テキストが黒い四角形で表示されてしまいます。

実際のフォント（Roboto）を表示するには、`test/flutter_test_config.dart` でフォントをロードする必要があります。

### 設定ファイル

```dart
// test/flutter_test_config.dart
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
  final possiblePaths = [
    Platform.environment['FLUTTER_ROOT'],
    // FVMを使用している場合はパスを追加
    // '/path/to/fvm/versions/x.x.x',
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
```

### 注意点

- `FLUTTER_ROOT` 環境変数が設定されていない場合は、Flutter SDKのパスを直接指定する必要があります
- FVMを使用している場合は、該当バージョンのパスを `_findFlutterRoot()` に追加してください
- `path` パッケージを `dev_dependencies` に追加する必要があります

## ディレクトリ構成

```
golden_test_app/
├── lib/
│   └── main.dart                    # アプリのメインコード
├── test/
│   ├── flutter_test_config.dart     # フォントローダー設定
│   ├── navigation_golden_test.dart  # ゴールデンテスト
│   └── goldens/                     # 生成されるゴールデン画像
│       └── en/
│           ├── light/               # ライトモード
│           │   ├── HomePage - 初期表示.png
│           │   └── NextPage - 遷移後の表示.png
│           └── dark/                # ダークモード
│               ├── HomePage - 初期表示.png
│               └── NextPage - 遷移後の表示.png
└── pubspec.yaml
```

## 依存パッケージ

```yaml
dependencies:
  golden_test: ^0.1.6

dev_dependencies:
  flutter_test:
    sdk: flutter
  path: ^1.9.1
```

## 参考リンク

- [golden_test パッケージ](https://pub.dev/packages/golden_test)
- [Flutter Golden Tests](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html)
