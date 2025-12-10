import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_test/golden_test.dart';
import 'package:golden_test_app/main.dart';

void main() {
  // ライトモードとダークモード両方でテスト
  goldenTestSupportedThemes = [Brightness.light, Brightness.dark];
  goldenTestThemeInTests = ThemeData.light();
  goldenTestDarkThemeInTests = ThemeData.dark();

  group('画面遷移のVRT', () {
    // ホームページの表示テスト
    goldenTest(
      name: 'HomePage - 初期表示',
      builder: (_) => const MyHomePage(),
    );

    // NextPageの表示テスト
    goldenTest(
      name: 'NextPage - 遷移後の表示',
      builder: (_) => const NextPage(),
    );

    // 画面遷移のテスト（ボタンタップ → 画面遷移 → 次ページの表示確認）
    testWidgets('ボタンタップで画面遷移し、NextPageが表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: const MyHomePage(),
        ),
      );

      // ホームページが表示されていることを確認
      expect(find.text('My Home Page'), findsOneWidget);
      expect(find.text('Next Page'), findsOneWidget);

      // ボタンをタップ
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next Page'));
      await tester.pumpAndSettle();

      // NextPageが表示されていることを確認
      expect(find.text('Welcome to the Next Page'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Next Page'), findsOneWidget);
    });
  });
}
